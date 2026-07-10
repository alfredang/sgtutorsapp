import SwiftUI

struct AboutView: View {
    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            Image(systemName: "graduationcap.circle.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(Theme.accent)
                            VStack(alignment: .leading) {
                                Text("Tertiary SGTutors")
                                    .font(.headline)
                                Text("Find home tutors in Singapore")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text("Search Singapore tutors by subject, level, region and gender, view verified profiles and reviews, and send an enquiry directly — no account needed.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                Section("Developer") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tertiary Infotech Academy Pte. Ltd.")
                            .font(.subheadline.weight(.semibold))
                        Link("tertiaryinfotech.com",
                             destination: URL(string: "https://www.tertiaryinfotech.com")!)
                            .font(.subheadline)
                    }
                    .padding(.vertical, 2)
                }
                Section("Legal") {
                    Link("Privacy Policy",
                         destination: URL(string: "https://sgtutors.tertiaryinfotech.com/privacy")!)
                    Link("SG Tutors Website",
                         destination: URL(string: "https://sgtutors.tertiaryinfotech.com")!)
                }
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(version)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .whitePage()
            .navigationTitle("About")
        }
    }
}

#Preview {
    AboutView()
}
