import HADashboardUIKit
import SwiftUI

/// The backups' encryption key (`ha-backup-config-encryption-key`): the emergency kit, the key
/// itself only when asked for, and the way to change it; or the way to set one when there is none.
struct DashboardBackupKeySection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let key: String?
    private let onChange: () -> Void
    @State private var isShowingKey = false

    init(host: Host, key: String?, onChange: @escaping () -> Void) {
        self.host = host
        self.key = key
        self.onChange = onChange
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        Section {
            if let key, !key.isEmpty {
                DashboardBackupKitRow(host: host, key: key)
                button(strings.showKey, strings.showKeyDescription, isShowingKey ? strings.hide : strings.show) {
                    isShowingKey.toggle()
                }
                if isShowingKey {
                    DashboardBackupKeyText(key: key)
                }
                button(strings.changeKey, strings.changeKeyDescription, strings.changeKeyAction, action: onChange)
            } else {
                button(strings.setKey, strings.setKeyDescription, strings.setKeyAction, action: onChange)
            }
        } header: {
            Text(strings.encryptionKey)
        } footer: {
            Text(strings.encryptionKeyDescription)
        }
    }

    private func button(
        _ title: String,
        _ description: String,
        _ label: String,
        action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            DashboardBackupLabel(title, description)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(label, action: action)
                .buttonStyle(.haBorderless)
                .haTextTint()
                .accessibilityLabel("\(label), \(title)")
        }
    }
}

#Preview {
    List {
        DashboardBackupKeySection(host: DashboardSystemPagesPreviewHost(), key: "ABCD-EFGH") {}
        DashboardBackupKeySection(host: DashboardSystemPagesPreviewHost(), key: nil) {}
    }
}
