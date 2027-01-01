import HADashboardUIKit
import SwiftUI
import UniformTypeIdentifiers

/// Handing a backup file to the server (`dialog-upload-backup`), in a sheet's stack: the file
/// picked on the device, sent to the server's own storage.
struct DashboardBackupUploadView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let hasSupervisor: Bool
    private let onUploaded: () -> Void
    @State private var file: URL?
    @State private var isPicking = false
    @State private var isUploading = false
    @State private var error: String?

    init(host: Host, hasSupervisor: Bool, file: URL? = nil, onUploaded: @escaping () -> Void) {
        self.host = host
        self.hasSupervisor = hasSupervisor
        self.onUploaded = onUploaded
        _file = State(initialValue: file)
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var isUnsupported: Bool {
        file.map { !BackupUpload.isSupported($0) } ?? false
    }

    var body: some View {
        HAInsetList {
            Section {
                Button {
                    isPicking = true
                } label: {
                    Label {
                        DashboardBackupLabel(file?.lastPathComponent ?? strings.uploadSelect, strings.uploadSupports)
                    } icon: {
                        MaterialDesignIconsImage(icon: .uploadIcon, size: 24)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isUploading)
                if isUnsupported {
                    HAAlertView(title: strings.uploadUnsupported, alertType: .warning) {
                        Text(strings.uploadUnsupportedText)
                    }
                    .listRowInsets(EdgeInsets())
                }
                if let error {
                    HAAlertView(error, alertType: .error)
                        .listRowInsets(EdgeInsets())
                }
            }
        }
        .backupBottomButton(strings.upload, isDisabled: file == nil || isUnsupported || isUploading) {
            Task {
                await upload()
            }
        }
        .overlay {
            if isUploading {
                ProgressView()
            }
        }
        .navigationTitle(strings.upload)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .interactiveDismissDisabled(isUploading)
        .fileImporter(isPresented: $isPicking, allowedContentTypes: Self.contentTypes) { result in
            error = nil
            switch result {
            case let .success(url): file = url
            case let .failure(failure): error = failure.localizedDescription
            }
        }
    }

    private static var contentTypes: [UTType] {
        [UTType("public.tar-archive") ?? .archive]
    }

    private func upload() async {
        guard let file else {
            return
        }
        isUploading = true
        defer { isUploading = false }
        error = nil
        // A file picked outside the app's folder is only readable while it is asked for.
        let isScoped = file.startAccessingSecurityScopedResource()
        defer {
            if isScoped {
                file.stopAccessingSecurityScopedResource()
            }
        }
        let agent = hasSupervisor ? BackupAgent.supervisorLocal : BackupAgent.coreLocal
        switch await host.systemPages(.uploadBackup(BackupUpload(file: file, agentIds: [agent]))) {
        case .success:
            dismiss()
            onUploaded()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupUploadView(host: DashboardSystemPagesPreviewHost(), hasSupervisor: true) {}
    }
}
