import HADashboardUIKit
import SwiftUI

/// The tags page of Home Assistant's settings (`ha-config-tags`), drawn the way the app's settings
/// are: each NFC tag or QR code with when it was last scanned. Writing a tag and changing one are
/// the tag dialog's work, which has no native version.
public struct DashboardTagsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        DashboardConfigListPage(
            host: host,
            title: strings.config.tagsTitle,
            request: .tags,
            read: ConfigTag.list(from:)
        ) { tags in
            Section {
                if tags.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.tagsNone)
                }
                ForEach(tags) { tag in
                    DashboardConfigRow(
                        title: tag.displayName,
                        lines: [lastScanned(tag), tag.description].compactMap { $0 }
                    ) {
                        DashboardConfigIcon(icon: .nfcVariantIcon)
                    }
                }
            }
        }
    }

    private func lastScanned(_ tag: ConfigTag) -> String {
        guard let date = tag.lastScanned else {
            return strings.config.tagsNeverScanned
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = context.presenter.language
        return strings.config.tagsLastScanned(formatter.localizedString(for: date, relativeTo: Date()))
    }
}

#Preview {
    NavigationStack {
        DashboardTagsPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
