import HADashboardUIKit
import SwiftUI

/// The labels page of Home Assistant's settings (`ha-config-labels`), drawn the way the app's
/// settings are: each label with its icon in its colour, and its description. Making and changing
/// labels is the label dialog's work, which has no native version.
public struct DashboardLabelsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        DashboardConfigListPage(
            host: host,
            title: strings.config.labelsTitle,
            request: .labels,
            read: ConfigLabel.list(from:)
        ) { labels in
            Section {
                if labels.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.labelsNone)
                }
                ForEach(labels) { label in
                    DashboardConfigRow(title: label.name, lines: [label.description].compactMap { $0 }) {
                        DashboardConfigIcon(
                            named: label.icon,
                            fallback: .labelIcon,
                            color: DashboardColor.color(named: label.color)
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardLabelsPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
}
