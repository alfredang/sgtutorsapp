import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            TutorsHomeView()
                .tabItem { Label("Tutors", systemImage: "magnifyingglass") }
            FeaturedView()
                .tabItem { Label("Featured", systemImage: "star.fill") }
            FeedbackView()
                .tabItem { Label("Feedback", systemImage: "bubble.left.and.bubble.right.fill") }
            AboutView()
                .tabItem { Label("About", systemImage: "info.circle.fill") }
        }
        .tint(Theme.accent)
    }
}

#Preview {
    MainTabView()
}
