import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: ConversationViewModel
    @State private var apiKeyInput: String = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("sk-...", text: $apiKeyInput)
                        .textContentType(.password)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("OpenAI API Key")
                } footer: {
                    Text("Your API key is stored securely in the iOS Keychain and never leaves your device except to authenticate with OpenAI.")
                }

                Section {
                    Button("Save") {
                        viewModel.saveAPIKey(apiKeyInput)
                        dismiss()
                    }
                    .disabled(apiKeyInput.isEmpty)
                }

                if viewModel.hasAPIKey {
                    Section {
                        Button("Remove API Key", role: .destructive) {
                            KeychainService.delete()
                            viewModel.hasAPIKey = false
                            apiKeyInput = ""
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.hasAPIKey {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
        }
    }
}
