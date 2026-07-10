import Foundation

// Mirrors the server's PUBLIC tutor shape (server/src/services/sanitize.ts).
// Only whitelisted, non-sensitive fields ever reach this app.

struct SubjectTag: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let slug: String
}

struct PublicTutor: Codable, Identifiable, Hashable {
    let id: String
    let displayName: String
    let gender: String
    let race: String
    let nationality: String
    let region: String
    let linkedinUrl: String?
    let photoUrl: String?
    let subjects: [SubjectTag]
    let levels: [SubjectTag]
    let highestQualification: String
    let education: String
    let profileText: String
    let studentsTaught: Int
    let experienceYears: Int
    let avgRating: Double?
    let reviewCount: Int
    let isVerified: Bool
    let isFeatured: Bool
}

struct Paged<T: Codable>: Codable {
    let items: [T]
    let page: Int
    let pageSize: Int
    let total: Int
}

struct Review: Codable, Identifiable {
    let id: String
    let reviewerName: String
    let rating: Int
    let comment: String
    let createdAt: String
}

struct Subject: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let slug: String
    let category: String
}

struct Level: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let slug: String
    let sortOrder: Int
}

struct EnquiryInput: Codable {
    let name: String
    let email: String
    let phone: String
    let message: String
    let turnstileToken: String
}

enum RegionOption: String, CaseIterable, Identifiable {
    case north, north_east, north_west, east, west, central
    var id: String { rawValue }
    var label: String {
        switch self {
        case .north: "North"
        case .north_east: "North-East"
        case .north_west: "North-West"
        case .east: "East"
        case .west: "West"
        case .central: "Central"
        }
    }
}

extension PublicTutor {
    var regionLabel: String { RegionOption(rawValue: region)?.label ?? region.capitalized }
    var genderLabel: String { gender.capitalized }
}
