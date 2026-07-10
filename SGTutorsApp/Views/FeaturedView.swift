import SwiftUI

@MainActor
@Observable
final class FeaturedModel {
    var tutors: [PublicTutor] = []
    var isLoading = false
    var loadError: String?

    func load(force: Bool = false) async {
        guard force || (tutors.isEmpty && loadError == nil) else { return }
        isLoading = true
        loadError = nil
        do {
            tutors = try await APIClient.shared.featuredTutors()
        } catch {
            loadError = error.localizedDescription
        }
        isLoading = false
    }
}

struct FeaturedView: View {
    @State private var model = FeaturedModel()

    var body: some View {
        NavigationStack {
            List {
                if let error = model.loadError {
                    ContentUnavailableView {
                        Label("Couldn't load featured tutors", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { Task { await model.load(force: true) } }
                            .buttonStyle(.borderedProminent)
                    }
                    .listRowBackground(Color.clear)
                } else if model.tutors.isEmpty && !model.isLoading {
                    ContentUnavailableView(
                        "No featured tutors",
                        systemImage: "star.slash",
                        description: Text("Check back soon — featured tutors are refreshed regularly."))
                        .listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(model.tutors) { tutor in
                            NavigationLink(value: tutor) {
                                TutorRow(tutor: tutor)
                            }
                            .listRowBackground(Theme.card)
                        }
                    } header: {
                        Text("Hand-picked, highly-rated tutors")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .whitePage()
            .navigationTitle("Featured")
            .navigationDestination(for: PublicTutor.self) { tutor in
                TutorDetailView(tutorId: tutor.id, placeholder: tutor)
            }
            .task { await model.load() }
            .refreshable { await model.load(force: true) }
            .overlay {
                if model.isLoading && model.tutors.isEmpty { ProgressView() }
            }
        }
    }
}

#Preview {
    FeaturedView()
}
