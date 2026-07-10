import SwiftUI

struct TutorDetailView: View {
    let tutorId: String
    let placeholder: PublicTutor?

    @State private var tutor: PublicTutor?
    @State private var reviews: [Review] = []
    @State private var reviewTotal = 0
    @State private var showEnquiry = false
    @State private var loadError: String?

    var body: some View {
        Group {
            if let tutor = tutor ?? placeholder {
                content(tutor)
            } else if let loadError {
                ContentUnavailableView {
                    Label("Couldn't load tutor", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(loadError)
                } actions: {
                    Button("Retry") { Task { await load() } }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                ProgressView()
            }
        }
        .navigationTitle("Tutor Profile")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private func load() async {
        loadError = nil
        if ProcessInfo.processInfo.arguments.contains("-screenshot-enquiry") {
            try? await Task.sleep(for: .seconds(1))
            showEnquiry = true
        }
        do {
            tutor = try await APIClient.shared.tutor(id: tutorId)
            let page = try await APIClient.shared.reviews(tutorId: tutorId)
            reviews = page.items
            reviewTotal = page.total
        } catch {
            if tutor == nil && placeholder == nil { loadError = error.localizedDescription }
        }
    }

    private func content(_ tutor: PublicTutor) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                header(tutor)
                statsRow(tutor)
                tagsCard(title: "Subjects", icon: "book.fill", tags: tutor.subjects.map(\.name))
                tagsCard(title: "Levels", icon: "graduationcap.fill", tags: tutor.levels.map(\.name))
                aboutCard(tutor)
                if !reviews.isEmpty { reviewsCard }
            }
            .padding()
            .padding(.bottom, 72)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            Button {
                showEnquiry = true
            } label: {
                Label("Send Enquiry", systemImage: "envelope.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            .padding(.horizontal)
            .padding(.bottom, 8)
            .background(.regularMaterial)
        }
        .sheet(isPresented: $showEnquiry) {
            EnquiryView(tutor: tutor)
        }
    }

    private func header(_ tutor: PublicTutor) -> some View {
        VStack(spacing: 10) {
            TutorAvatar(tutor: tutor, size: 96)
            HStack(spacing: 6) {
                Text(tutor.displayName)
                    .font(.title2.weight(.bold))
                if tutor.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Theme.verified)
                        .accessibilityLabel("Verified tutor")
                }
            }
            HStack(spacing: 8) {
                if tutor.isFeatured {
                    badge("Featured", color: Theme.featured)
                }
                if tutor.isVerified {
                    badge("Verified", color: Theme.verified)
                }
            }
            if let rating = tutor.avgRating {
                HStack(spacing: 4) {
                    ForEach(1...5, id: \.self) { i in
                        Image(systemName: i <= Int(rating.rounded()) ? "star.fill" : "star")
                            .font(.subheadline)
                            .foregroundStyle(Theme.star)
                    }
                    Text(String(format: "%.1f · %d review%@", rating, tutor.reviewCount,
                                tutor.reviewCount == 1 ? "" : "s"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            if let linkedin = tutor.linkedinUrl, let url = URL(string: linkedin) {
                Link(destination: url) {
                    Label("LinkedIn Profile", systemImage: "link")
                        .font(.subheadline)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private func badge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }

    private func statsRow(_ tutor: PublicTutor) -> some View {
        HStack(spacing: 12) {
            stat(value: "\(tutor.experienceYears)", label: "Years Exp.", icon: "briefcase.fill")
            stat(value: "\(tutor.studentsTaught)", label: "Students", icon: "person.2.fill")
            stat(value: tutor.regionLabel, label: "Region", icon: "mappin.and.ellipse")
        }
    }

    private func stat(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(Theme.accent)
            Text(value)
                .font(.subheadline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
    }

    private func tagsCard(title: String, icon: String, tags: [String]) -> some View {
        card(title: title, icon: icon) {
            FlowLayout(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.accent.opacity(0.1), in: Capsule())
                        .foregroundStyle(Theme.accent)
                }
            }
        }
    }

    private func aboutCard(_ tutor: PublicTutor) -> some View {
        card(title: "About", icon: "person.text.rectangle.fill") {
            VStack(alignment: .leading, spacing: 10) {
                row("Qualification", tutor.highestQualification)
                row("Education", tutor.education)
                row("Gender", tutor.genderLabel)
                if !tutor.profileText.isEmpty {
                    Divider()
                    Text(tutor.profileText)
                        .font(.body)
                }
            }
        }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 100, alignment: .leading)
            Text(value)
                .font(.subheadline)
            Spacer(minLength: 0)
        }
    }

    private var reviewsCard: some View {
        card(title: "Reviews (\(reviewTotal))", icon: "star.bubble.fill") {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(reviews) { review in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(review.reviewerName)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { i in
                                    Image(systemName: i <= review.rating ? "star.fill" : "star")
                                        .font(.caption2)
                                        .foregroundStyle(Theme.star)
                                }
                            }
                        }
                        Text(review.comment)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    if review.id != reviews.last?.id { Divider() }
                }
            }
        }
    }

    private func card(title: String, icon: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(Theme.accent)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
    }
}

/// Minimal wrapping flow layout for tag chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, totalWidth: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            totalWidth = max(totalWidth, x - spacing)
        }
        return (CGSize(width: totalWidth, height: y + rowHeight), positions)
    }
}
