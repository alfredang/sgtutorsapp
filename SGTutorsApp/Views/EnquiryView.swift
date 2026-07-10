import SwiftUI

struct EnquiryView: View {
    let tutor: PublicTutor

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var message = ""
    @State private var isSending = false
    @State private var errorMessage: String?
    @State private var sent = false

    private var emailValid: Bool {
        email.contains("@") && email.contains(".") && email.count >= 6
    }

    private var phoneValid: Bool {
        phone.range(of: #"^(\+65\s?)?[689]\d{7}$"#, options: .regularExpression) != nil
    }

    private var formValid: Bool {
        name.trimmingCharacters(in: .whitespaces).count >= 2
            && emailValid && phoneValid
            && message.trimmingCharacters(in: .whitespaces).count >= 10
    }

    var body: some View {
        NavigationStack {
            Group {
                if sent {
                    successView
                } else {
                    form
                }
            }
            .whitePage()
            .navigationTitle("Enquiry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var form: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    TutorAvatar(tutor: tutor, size: 44)
                    VStack(alignment: .leading) {
                        Text(tutor.displayName)
                            .font(.headline)
                        Text("Your enquiry is emailed to this tutor")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Section("Your details") {
                TextField("Name", text: $name)
                    .textContentType(.name)
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Singapore mobile (e.g. 9123 4567)", text: $phone)
                    .textContentType(.telephoneNumber)
                    .keyboardType(.phonePad)
            }
            Section {
                TextEditor(text: $message)
                    .frame(minHeight: 120)
                    .scrollContentBackground(.hidden)
                    .overlay(alignment: .topLeading) {
                        if message.isEmpty {
                            Text("Tell the tutor what you need — subject, level, schedule, location…")
                                .foregroundStyle(.tertiary)
                                .padding(.top, 8)
                                .allowsHitTesting(false)
                        }
                    }
            } header: {
                Text("Message")
            } footer: {
                Text("At least 10 characters. Your contact details are shared only with this tutor.")
            }
            if let errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .font(.subheadline)
                }
            }
            Section {
                Button {
                    Task { await send() }
                } label: {
                    HStack {
                        Spacer()
                        if isSending {
                            ProgressView()
                        } else {
                            Label("Send Enquiry", systemImage: "paperplane.fill")
                                .font(.headline)
                        }
                        Spacer()
                    }
                }
                .disabled(!formValid || isSending)
                .listRowBackground(formValid ? Theme.accent : Color(.systemGray4))
                .foregroundStyle(.white)
            }
        }
    }

    private var successView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.verified)
            Text("Enquiry Sent")
                .font(.title2.weight(.bold))
            Text("\(tutor.displayName) has been notified by email and will contact you directly.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Done") { dismiss() }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }

    private func send() async {
        isSending = true
        errorMessage = nil
        do {
            try await APIClient.shared.sendEnquiry(
                tutorId: tutor.id,
                input: EnquiryInput(
                    name: name.trimmingCharacters(in: .whitespaces),
                    email: email.trimmingCharacters(in: .whitespaces).lowercased(),
                    phone: phone.replacingOccurrences(of: " ", with: ""),
                    message: message.trimmingCharacters(in: .whitespaces),
                    turnstileToken: "ios-app"))
            sent = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isSending = false
    }
}
