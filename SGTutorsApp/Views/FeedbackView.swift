import SwiftUI

struct FeedbackView: View {
    @State private var title = ""
    @State private var message = ""

    private var whatsAppURL: URL? {
        var comps = URLComponents(string: "https://wa.me/6588666375")
        let text = "Feedback — Tertiary SGTutors\n\(title)\n\n\(message)"
        comps?.queryItems = [URLQueryItem(name: "text", value: text)]
        return comps?.url
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                } header: {
                    Text("Title")
                } footer: {
                    Text("A short summary of your feedback.")
                }
                Section("Message") {
                    TextEditor(text: $message)
                        .frame(minHeight: 140)
                        .scrollContentBackground(.hidden)
                        .overlay(alignment: .topLeading) {
                            if message.isEmpty {
                                Text("Tell us what you like or what we can improve…")
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 8)
                                    .allowsHitTesting(false)
                            }
                        }
                }
                Section {
                    if let url = whatsAppURL {
                        Link(destination: url) {
                            HStack {
                                Spacer()
                                Label("Send via WhatsApp", systemImage: "paperplane.fill")
                                    .font(.headline)
                                Spacer()
                            }
                        }
                        .disabled(title.isEmpty && message.isEmpty)
                        .listRowBackground(Theme.accent)
                        .foregroundStyle(.white)
                    }
                }
            }
            .whitePage()
            .navigationTitle("Feedback")
        }
    }
}

#Preview {
    FeedbackView()
}
