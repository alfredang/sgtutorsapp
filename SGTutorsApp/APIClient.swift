import Foundation

enum APIError: LocalizedError {
    case badStatus(Int, String)
    case invalidURL

    var errorDescription: String? {
        switch self {
        case .badStatus(let code, let message):
            message.isEmpty ? "Request failed (HTTP \(code))" : message
        case .invalidURL:
            "Invalid URL"
        }
    }
}

/// Thin async client for the SG Tutors public API. Read-only endpoints plus
/// the enquiry POST — no auth, no admin surface.
struct APIClient {
    static let shared = APIClient()
    let base = URL(string: "https://sgtutors.tertiaryinfotech.com/api")!

    private func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        var comps = URLComponents(url: base.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty { comps.queryItems = query }
        guard let url = comps.url else { throw APIError.invalidURL }
        let (data, response) = try await URLSession.shared.data(from: url)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200 ..< 300).contains(code) else {
            throw APIError.badStatus(code, Self.serverMessage(data))
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private static func serverMessage(_ data: Data) -> String {
        (try? JSONDecoder().decode([String: String].self, from: data))?["error"] ?? ""
    }

    func searchTutors(q: String?, subject: String?, level: String?,
                      region: String?, gender: String?, page: Int) async throws -> Paged<PublicTutor> {
        var query: [URLQueryItem] = [URLQueryItem(name: "page", value: String(page))]
        if let q, !q.isEmpty { query.append(URLQueryItem(name: "q", value: q)) }
        if let subject { query.append(URLQueryItem(name: "subject", value: subject)) }
        if let level { query.append(URLQueryItem(name: "level", value: level)) }
        if let region { query.append(URLQueryItem(name: "region", value: region)) }
        if let gender { query.append(URLQueryItem(name: "gender", value: gender)) }
        return try await get("tutors", query: query)
    }

    func featuredTutors() async throws -> [PublicTutor] {
        try await get("tutors/featured")
    }

    func tutor(id: String) async throws -> PublicTutor {
        try await get("tutors/\(id)")
    }

    func reviews(tutorId: String, page: Int = 1) async throws -> Paged<Review> {
        try await get("tutors/\(tutorId)/reviews", query: [URLQueryItem(name: "page", value: String(page))])
    }

    func subjects() async throws -> [Subject] {
        try await get("subjects")
    }

    func levels() async throws -> [Level] {
        try await get("levels")
    }

    func sendEnquiry(tutorId: String, input: EnquiryInput) async throws {
        let url = base.appendingPathComponent("tutors/\(tutorId)/enquiries")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(input)
        let (data, response) = try await URLSession.shared.data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200 ..< 300).contains(code) else {
            throw APIError.badStatus(code, Self.serverMessage(data))
        }
    }
}
