import HADashboardUIKit
import SwiftUI

/// Replacing the backups' encryption key, or setting the first one, in a sheet's stack: the old
/// key to keep, the new one, and that it is saved.
struct DashboardBackupChangeKeyView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let oldKey: String?
    private let onChanged: () -> Void
    @State private var step: DashboardBackupChangeKeyStep
    @State private var newKey: String
    @State private var isSaving = false
    @State private var failure: String?

    /// - Parameters:
    ///   - oldKey: The key being replaced; `nil` to set the first one.
    ///   - onChanged: Called once the server took the new key.
    init(
        host: Host,
        oldKey: String?,
        newKey: String = BackupEncryptionKey.generate(),
        step: DashboardBackupChangeKeyStep? = nil,
        onChanged: @escaping () -> Void
    ) {
        let oldKey = oldKey.flatMap { $0.isEmpty ? nil : $0 }
        self.host = host
        self.oldKey = oldKey
        self.onChanged = onChanged
        _newKey = State(initialValue: newKey)
        _step = State(initialValue: step ?? (oldKey == nil ? .new : .current))
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var title: String {
        switch step {
        case .current: strings.changeKeyCurrentTitle
        case .new: oldKey == nil ? strings.setKey : strings.changeKeyNewTitle
        case .done: ""
        }
    }

    var body: some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    leadingButton
                }
            }
            .interactiveDismissDisabled(step == .new)
            .systemPagesFailureAlert($failure)
    }

    @ViewBuilder
    private var leadingButton: some View {
        switch step {
        case .current:
            Button(panelStrings.cancelLabel) {
                dismiss()
            }
        case .new:
            if oldKey == nil {
                Button(panelStrings.cancelLabel) {
                    dismiss()
                }
            } else {
                Button(strings.back, systemImage: "chevron.backward") {
                    step = .current
                }
            }
        case .done:
            CloseButton()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .current:
            keyList(strings.changeKeyCurrentDescription, key: oldKey ?? "", isOldKey: true)
                .backupBottomButton(strings.next) {
                    step = .new
                }
        case .new:
            keyList(
                oldKey == nil ? strings.setKeyNewDescription : strings.changeKeyNewDescription,
                key: newKey,
                isOldKey: false
            )
            .backupBottomButton(
                oldKey == nil ? strings.setKey : strings.changeKey,
                isDisabled: isSaving,
                isDestructive: oldKey != nil
            ) {
                Task {
                    await save()
                }
            }
        case .done:
            VStack(spacing: DesignSystem.Spaces.two) {
                MaterialDesignIconsImage(icon: .checkIcon, size: 64)
                    .foregroundStyle(Color.haSuccessColor)
                Text(oldKey == nil ? strings.setKeyDoneTitle : strings.changeKeyDoneTitle)
                    .haFont(.title2)
                    .multilineTextAlignment(.center)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .backupBottomButton(strings.done) {
                dismiss()
            }
        }
    }

    private func keyList(_ description: String, key: String, isOldKey: Bool) -> some View {
        HAInsetList {
            Section {
                DashboardBackupKeyText(key: key)
                DashboardBackupKitRow(host: host, key: key, isOldKey: isOldKey)
            } header: {
                Text(description)
                    .haFont(.subheadline)
                    .textCase(nil)
            }
        }
    }

    /// The key alone is saved, and what the server refuses is said with the key still shown.
    private func save() async {
        isSaving = true
        defer { isSaving = false }
        switch await host.systemPages(.updateBackupConfig(BackupSettings.encryptionKey(newKey))) {
        case .success:
            onChanged()
            step = .done
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupChangeKeyView(host: DashboardSystemPagesPreviewHost(), oldKey: "ABCD-EFGH") {}
    }
}
