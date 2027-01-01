import HADashboardUIKit
import SwiftUI

/// Off-site backups on Home Assistant Cloud (`cloud-backup-pref`): what they are, and the way to
/// the backups' own settings, where they are set up. The frontend's card with the last and the
/// next backup reads the backups' configuration, which is the backups pages' to show.
struct DashboardCloudBackupView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host

    private enum Constants {
        static var documentation: URL? { URL(string: "https://support.nabucasa.com/hc/en-us/sections/26353804834973") }
        static var backups: String { "/config/backup?historyBack=1" }
    }

    var body: some View {
        let cloud = strings.cloud
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                DashboardCloudCard(title: cloud.backupCardTitle) {
                    DashboardCloudParagraph(cloud.backupInfo)
                    DashboardCloudBullets(cloud.backupBullets)
                } actions: {
                    Button(cloud.learnMore) {
                        if let url = Constants.documentation {
                            openURL(url)
                        }
                    }
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
                }
                DashboardCloudCard(title: cloud.backupStatusTitle) {
                    EmptyView()
                } actions: {
                    DashboardVoiceLink(host: host, address: Constants.backups) {
                        Text(cloud.backupConfigure)
                    }
                    .buttonStyle(.haCompact())
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudBackupView(host: DashboardVoicePreviewHost())
    }
}
