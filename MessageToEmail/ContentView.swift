import SwiftUI

struct ContentView: View {
    @StateObject private var keychain = KeychainStorage.shared
    @State private var contactName = ""
    @State private var messagesText = ""
    @State private var isGenerating = false
    @State private var generatedEmail: GeneratedEmail?
    @State private var errorMessage: String?
    @State private var showingSettings = false
    @State private var showingResult = false

    var canGenerate: Bool {
        !keychain.apiKey.isEmpty && !messagesText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                // API key warning
                if keychain.apiKey.isEmpty {
                    Section {
                        Label("Add your Anthropic API key in Settings to get started.", systemImage: "key.fill")
                            .foregroundStyle(.orange)
                            .font(.subheadline)
                    }
                }

                Section {
                    TextField("Contact or group name (e.g. Mom, Work Team)", text: $contactName)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Who is this conversation with?")
                }

                Section {
                    TextEditor(text: $messagesText)
                        .frame(minHeight: 220)
                        .overlay(alignment: .topLeading) {
                            if messagesText.isEmpty {
                                Text("Paste your copied messages here.\n\nIn Messages: long-press a bubble → select messages → tap Copy.")
                                    .foregroundStyle(.secondary)
                                    .font(.subheadline)
                                    .padding(.top, 8)
                                    .padding(.leading, 4)
                                    .allowsHitTesting(false)
                            }
                        }

                    if !messagesText.isEmpty {
                        Button("Clear", role: .destructive) {
                            messagesText = ""
                        }
                    }
                } header: {
                    Text("Message text")
                } footer: {
                    if !messagesText.isEmpty {
                        Text("\(messagesText.count) characters")
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button {
                        Task { await generateEmail() }
                    } label: {
                        HStack {
                            Spacer()
                            if isGenerating {
                                ProgressView()
                                    .padding(.trailing, 8)
                                Text("Generating…")
                            } else {
                                Image(systemName: "envelope.fill")
                                    .padding(.trailing, 4)
                                Text("Generate Email")
                            }
                            Spacer()
                        }
                    }
                    .disabled(!canGenerate || isGenerating)
                }

                if let error = errorMessage {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                    }
                }
            }
            .navigationTitle("Msg → Email")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingResult) {
                if let email = generatedEmail {
                    EmailResultView(email: email)
                }
            }
        }
    }

    private func generateEmail() async {
        guard canGenerate else { return }
        isGenerating = true
        errorMessage = nil

        let client = AnthropicClient(apiKey: keychain.apiKey)
        let contact = contactName.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayContact = contact.isEmpty ? "the contact" : contact

        do {
            let email = try await client.generateEmail(
                from: messagesText,
                contact: displayContact
            )
            generatedEmail = email
            showingResult = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isGenerating = false
    }
}

#Preview {
    ContentView()
}
