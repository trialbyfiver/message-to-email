import SwiftUI

struct SettingsView: View {
    @StateObject private var keychain = KeychainStorage.shared
    @Environment(\.dismiss) private var dismiss
    @State private var apiKeyInput = ""
    @State private var showingKey = false
    @State private var saved = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Group {
                            if showingKey {
                                TextField("sk-ant-...", text: $apiKeyInput)
                                    .font(.system(.body, design: .monospaced))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                            } else {
                                SecureField("sk-ant-...", text: $apiKeyInput)
                                    .font(.system(.body, design: .monospaced))
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                            }
                        }

                        Button {
                            showingKey.toggle()
                        } label: {
                            Image(systemName: showingKey ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Anthropic API Key")
                } footer: {
                    Text("Get your key at console.anthropic.com. Stored securely in the iOS Keychain.")
                }

                Section {
                    Button {
                        keychain.save(apiKey: apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines))
                        withAnimation { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Spacer()
                            Label(
                                saved ? "Saved!" : "Save API Key",
                                systemImage: saved ? "checkmark.circle.fill" : "key.fill"
                            )
                            .foregroundStyle(saved ? .green : .accentColor)
                            Spacer()
                        }
                    }
                    .disabled(apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if !keychain.apiKey.isEmpty {
                        Button("Remove API Key", role: .destructive) {
                            keychain.delete()
                            apiKeyInput = ""
                        }
                    }
                }

                Section("About") {
                    LabeledContent("Model", value: "Claude Opus 4.6")
                    LabeledContent("Version", value: "1.0")
                    Link("Anthropic Console", destination: URL(string: "https://console.anthropic.com")!)
                    Link("GitHub", destination: URL(string: "https://github.com")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                apiKeyInput = keychain.apiKey
            }
        }
    }
}

#Preview {
    SettingsView()
}
