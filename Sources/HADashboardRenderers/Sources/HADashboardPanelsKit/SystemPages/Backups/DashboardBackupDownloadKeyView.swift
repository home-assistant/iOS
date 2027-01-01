import HADashboardUIKit
import SwiftUI

/// Asking for the key a backup was encrypted with before it is downloaded
/// (`dialog-download-decrypted-backup`), in a sheet's stack: the key, the download once the server
/// says it decrypts the backup, and the way to download it as it is, encrypted.
struct DashboardBackupDownloadKeyView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    private let backupId: String
    private let agentId: String
    @State private var key = ""
    @State private var error: String?
    @State private var isChecking = false

    init(host: Host, backupId: String, agentId: String, error: String? = nil) {
        self.host = host
        self.backupId = backupId
        self.agentId = agentId
        _error = State(initialValue: error)
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        HAFormPage(spacing: DesignSystem.Spaces.two) {
            HAFormNote(strings.downloadDescription)
            HAInput(label: strings.encryptionKey, text: $key, keepsCase: true, type: .password)
            if let error {
                HAAlertView(error, alertType: .error)
            }
            HAFormNote {
                Text(strings.downloadEncryptedNote)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                Button(strings.downloadEncrypted) {
                    Task {
                        await open(password: nil)
                    }
                }
                // Only the button itself: a row of a list is pressed anywhere for a button without a style.
                .buttonStyle(.borderless)
                .haFont(.footnote)
                // The words around it are gray in the system's look.
                .foregroundStyle(.tint)
            }
        }
        .dashboardBottomButtons {
            Button {
                Task {
                    await download()
                }
            } label: {
                Text(strings.download)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
            .disabled(key.isEmpty || isChecking)
        }
        .navigationTitle(strings.downloadTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
    }

    /// `_submit`: the file is fetched once the server says the key decrypts it.
    private func download() async {
        isChecking = true
        defer { isChecking = false }
        error = nil
        let check = SystemPagesServerRequest.canDecryptBackupOnDownload(id: backupId, agentId: agentId, password: key)
        switch await host.systemPages(check) {
        case .success:
            await open(password: key)
        case let .failure(failure):
            switch BackupDownload.CheckFailure(code: failure.code) {
            case .passwordIncorrect: error = strings.incorrectKey
            case .decryptNotSupported: error = strings.decryptionNotSupported
            case .unknown: error = failure.message ?? panelStrings.errorLabel
            }
        }
    }

    private func open(password: String?) async {
        let path = BackupDownload.path(backupId: backupId, agentId: agentId, password: password)
        switch await DashboardLogsDownload.url(of: path, host: host) {
        case let .success(url):
            openURL(url)
            dismiss()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupDownloadKeyView(
            host: DashboardSystemPagesPreviewHost(),
            backupId: "a1",
            agentId: "backup.local"
        )
    }
}
