import HADashboardUI
import SwiftUI
import UIKit

/// Makes a long-lived access token (`ha-long-lived-access-token-dialog`): a name no other token
/// has, then the token itself, shown once, with a button to copy it and one to show it as a QR
/// code.
struct DashboardProfileCreateTokenSheet: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var token: String?
    @State private var isCreating = false
    @State private var error: String?
    @State private var hasCopied = false
    @State private var showsQRCode = false

    /// The names of the tokens there are, which a new one may not take whatever its case.
    let existingNames: [String]
    /// Makes the token: the token, or why it was not made.
    let onCreate: (String) async -> Result<String, DashboardPanelError>

    var body: some View {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let isDuplicate = existingNames.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() == trimmed.lowercased()
        }
        NavigationStack {
            Form {
                if let error {
                    Label(error, systemSymbol: .exclamationmarkCircleFill)
                        .foregroundStyle(Color.haErrorColor)
                }
                if let token {
                    Section {
                        Text(token)
                            .font(.callout.monospaced())
                            .textSelection(.enabled)
                        Button {
                            UIPasteboard.general.string = token
                            hasCopied = true
                        } label: {
                            Label(hasCopied ? strings.profileCopied : strings.profileCopy, systemSymbol: .docOnDoc)
                        }
                        if showsQRCode {
                            HAQRCode(data: token)
                                .frame(maxWidth: .infinity)
                        } else {
                            Button {
                                showsQRCode = true
                            } label: {
                                Label(strings.profileAccessTokensGenerateQRCode, systemSymbol: .qrcode)
                            }
                        }
                    } footer: {
                        Text(strings.profileAccessTokensPromptCopy)
                    }
                } else {
                    Section {
                        TextField(strings.profileAccessTokensName, text: $name)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onSubmit {
                                Task {
                                    await create()
                                }
                            }
                    } footer: {
                        if isDuplicate {
                            Text(strings.profileAccessTokensNameExists)
                                .foregroundStyle(Color.haErrorColor)
                        }
                    }
                }
            }
            .navigationTitle(token == nil
                ? strings.profileAccessTokensCreate
                : strings.profileAccessTokensCreatedTitle(name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if token == nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(strings.cancelLabel) {
                            dismiss()
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if isCreating {
                            ProgressView()
                        } else {
                            Button(strings.profileAccessTokensCreate) {
                                Task {
                                    await create()
                                }
                            }
                            .disabled(trimmed.isEmpty || isDuplicate)
                        }
                    }
                } else {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(strings.closeLabel) {
                            dismiss()
                        }
                    }
                }
            }
        }
        // A token on screen is not lost to a swipe: it is never shown again.
        .interactiveDismissDisabled(token != nil || !name.isEmpty)
    }

    private func create() async {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isCreating, !existingNames.contains(where: {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == trimmed.lowercased()
        }) else {
            return
        }
        isCreating = true
        error = nil
        switch await onCreate(trimmed) {
        case let .success(created):
            name = trimmed
            token = created
        case let .failure(failure):
            error = failure.message ?? strings.profileAccessTokensCreateFailed
        }
        isCreating = false
    }
}

#Preview {
    DashboardProfileCreateTokenSheet(existingNames: ["Node-RED"]) { _ in
        .success("eyJhbGciOiJIUzI1NiJ9.preview-token")
    }
}
