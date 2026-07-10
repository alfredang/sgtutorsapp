import SwiftUI

@MainActor
@Observable
final class TutorSearchModel {
    var query = ""
    var subject: Subject?
    var level: Level?
    var region: RegionOption?
    var gender: String?

    var tutors: [PublicTutor] = []
    var featured: [PublicTutor] = []
    var subjects: [Subject] = []
    var levels: [Level] = []
    var total = 0
    var page = 1
    var isLoading = false
    var loadError: String?

    private var loadTask: Task<Void, Never>?

    var hasFilters: Bool {
        subject != nil || level != nil || region != nil || gender != nil || !query.isEmpty
    }

    var canLoadMore: Bool { tutors.count < total }

    func initialLoad() async {
        guard tutors.isEmpty, featured.isEmpty, loadError == nil else { return }
        async let f = try? APIClient.shared.featuredTutors()
        async let s = try? APIClient.shared.subjects()
        async let l = try? APIClient.shared.levels()
        featured = (await f) ?? []
        subjects = (await s) ?? []
        levels = (await l) ?? []
        await search(reset: true)
    }

    func search(reset: Bool) async {
        if reset { page = 1 }
        isLoading = true
        loadError = nil
        do {
            let result = try await APIClient.shared.searchTutors(
                q: query, subject: subject?.slug, level: level?.slug,
                region: region?.rawValue, gender: gender, page: page)
            total = result.total
            tutors = reset ? result.items : tutors + result.items
        } catch {
            loadError = error.localizedDescription
        }
        isLoading = false
    }

    func debouncedSearch() {
        loadTask?.cancel()
        loadTask = Task {
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await search(reset: true)
        }
    }

    func loadMore() async {
        guard !isLoading, canLoadMore else { return }
        page += 1
        await search(reset: false)
    }
}

struct TutorsHomeView: View {
    @State private var model = TutorSearchModel()
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            List {
                if !model.featured.isEmpty && !model.hasFilters {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(model.featured) { tutor in
                                    NavigationLink(value: tutor) {
                                        FeaturedTutorCard(tutor: tutor)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                    } header: {
                        Label("Featured Tutors", systemImage: "star.fill")
                    }
                }

                Section {
                    filterBar
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 0))
                        .listRowBackground(Color.clear)

                    if let error = model.loadError {
                        ContentUnavailableView {
                            Label("Couldn't load tutors", systemImage: "wifi.exclamationmark")
                        } description: {
                            Text(error)
                        } actions: {
                            Button("Retry") { Task { await model.search(reset: true) } }
                                .buttonStyle(.borderedProminent)
                        }
                    } else if model.tutors.isEmpty && !model.isLoading {
                        ContentUnavailableView(
                            "No tutors found",
                            systemImage: "person.crop.circle.badge.questionmark",
                            description: Text("Try removing a filter or using a different keyword."))
                    } else {
                        ForEach(model.tutors) { tutor in
                            NavigationLink(value: tutor) {
                                TutorRow(tutor: tutor)
                            }
                            .listRowBackground(Theme.card)
                        }
                        if model.canLoadMore {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                            .task { await model.loadMore() }
                        }
                    }
                } header: {
                    if model.total > 0 {
                        Text("\(model.total) tutor\(model.total == 1 ? "" : "s")")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .whitePage()
            .navigationTitle("SG Tutors")
            .navigationDestination(for: PublicTutor.self) { tutor in
                TutorDetailView(tutorId: tutor.id, placeholder: tutor)
            }
            .searchable(text: $model.query, prompt: "Search name, subject or keyword")
            .onChange(of: model.query) { model.debouncedSearch() }
            .task {
                await model.initialLoad()
                // Screenshot automation: -screenshot-detail auto-opens the first tutor
                if ProcessInfo.processInfo.arguments.contains("-screenshot-detail"),
                   let first = model.featured.first ?? model.tutors.first {
                    path.append(first)
                }
            }
            .refreshable { await model.search(reset: true) }
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterMenu(title: model.subject?.name ?? "Subject", isActive: model.subject != nil) {
                    Button("All Subjects") { model.subject = nil; model.debouncedSearch() }
                    ForEach(groupedSubjects, id: \.0) { category, items in
                        Section(category) {
                            ForEach(items) { s in
                                Button(s.name) { model.subject = s; model.debouncedSearch() }
                            }
                        }
                    }
                }
                FilterMenu(title: model.level?.name ?? "Level", isActive: model.level != nil) {
                    Button("All Levels") { model.level = nil; model.debouncedSearch() }
                    ForEach(model.levels) { l in
                        Button(l.name) { model.level = l; model.debouncedSearch() }
                    }
                }
                FilterMenu(title: model.region?.label ?? "Region", isActive: model.region != nil) {
                    Button("All Regions") { model.region = nil; model.debouncedSearch() }
                    ForEach(RegionOption.allCases) { r in
                        Button(r.label) { model.region = r; model.debouncedSearch() }
                    }
                }
                FilterMenu(title: model.gender.map { $0.capitalized } ?? "Gender", isActive: model.gender != nil) {
                    Button("Any Gender") { model.gender = nil; model.debouncedSearch() }
                    Button("Female") { model.gender = "female"; model.debouncedSearch() }
                    Button("Male") { model.gender = "male"; model.debouncedSearch() }
                }
            }
            .padding(.trailing, 16)
        }
    }

    private var groupedSubjects: [(String, [Subject])] {
        Dictionary(grouping: model.subjects, by: \.category)
            .sorted { $0.key < $1.key }
    }
}

private struct FilterMenu<Content: View>: View {
    let title: String
    let isActive: Bool
    @ViewBuilder let content: Content

    var body: some View {
        Menu {
            content
        } label: {
            HStack(spacing: 4) {
                Text(title)
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isActive ? Theme.accent.opacity(0.15) : Theme.chip,
                        in: Capsule())
            .foregroundStyle(isActive ? Theme.accent : .primary)
        }
    }
}

struct TutorRow: View {
    let tutor: PublicTutor

    var body: some View {
        HStack(spacing: 12) {
            TutorAvatar(tutor: tutor, size: 56)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(tutor.displayName)
                        .font(.headline)
                        .lineLimit(1)
                    if tutor.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.subheadline)
                            .foregroundStyle(Theme.verified)
                            .accessibilityLabel("Verified tutor")
                    }
                }
                Text(tutor.subjects.prefix(3).map(\.name).joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: 10) {
                    if let rating = tutor.avgRating {
                        Label(String(format: "%.1f", rating), systemImage: "star.fill")
                            .foregroundStyle(Theme.star)
                    }
                    Label("\(tutor.experienceYears) yr", systemImage: "briefcase")
                    Label(tutor.regionLabel, systemImage: "mappin.and.ellipse")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

struct FeaturedTutorCard: View {
    let tutor: PublicTutor

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TutorAvatar(tutor: tutor, size: 44)
                Spacer()
                Image(systemName: "star.fill")
                    .foregroundStyle(Theme.featured)
                    .accessibilityLabel("Featured")
            }
            Text(tutor.displayName)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            Text(tutor.subjects.prefix(2).map(\.name).joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2, reservesSpace: true)
            if let rating = tutor.avgRating {
                Label(String(format: "%.1f (%d)", rating, tutor.reviewCount), systemImage: "star.fill")
                    .font(.caption2)
                    .foregroundStyle(Theme.star)
            }
        }
        .padding(12)
        .frame(width: 150, alignment: .leading)
        .cardSurface()
    }
}

struct TutorAvatar: View {
    let tutor: PublicTutor
    let size: CGFloat

    var body: some View {
        AsyncImage(url: tutor.photoUrl.flatMap(URL.init)) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            ZStack {
                Theme.accent.opacity(0.12)
                Text(initials)
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundStyle(Theme.accent)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }

    private var initials: String {
        tutor.displayName.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined()
    }
}

#Preview {
    TutorsHomeView()
}
