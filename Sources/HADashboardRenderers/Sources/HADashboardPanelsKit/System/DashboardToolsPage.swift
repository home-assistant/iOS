import HADashboardUIKit
import SwiftUI

/// The developer tools (`ha-panel-tools`), drawn the way the app's settings are: a row for each of
/// their tabs the server has, each pushing it.
public struct DashboardToolsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        HAInsetList {
            Section {
                ForEach(ToolsTab.listed(components: host.context.hass.components), id: \.self) { tab in
                    DashboardConfigNavigationRow(
                        path: tab.path,
                        title: title(of: tab),
                        icon: tab.icon,
                        onUnavailable: { host.presentUnavailable(title(of: tab)) }
                    )
                }
            }
        }
        .navigationTitle(strings.toolsTitle)
        .navigationBarTitleDisplayMode(.large)
    }

    private func title(of tab: ToolsTab) -> String {
        switch tab {
        case .yaml: strings.toolsYAML
        case .state: strings.toolsStates
        case .action: strings.toolsActions
        case .actionHistory: strings.toolsActionHistory
        case .template: strings.toolsTemplate
        case .event: strings.toolsEvents
        case .debugConsole: strings.toolsDebugConsole
        case .statistics: strings.toolsStatistics
        case .assist: strings.toolsAssist
        }
    }
}

#Preview {
    NavigationStack {
        DashboardToolsPage(host: DashboardPanelsPreviewHost())
    }
}
