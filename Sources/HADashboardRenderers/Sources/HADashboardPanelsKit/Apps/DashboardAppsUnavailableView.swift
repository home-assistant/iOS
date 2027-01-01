import HADashboardUIKit
import SwiftUI

/// What an address of the Apps settings draws whose page has no native version: the host is
/// told, as for any other page it cannot show, and the page says what it is.
struct DashboardAppsUnavailableView<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @ObservedObject var host: Host
    let route: AppsRoute

    private var name: String {
        switch route {
        case .available, .addRepository: strings.storeTitle
        case .repositories: strings.storeRepositories
        case .registries: strings.storeRegistries
        case let .app(_, tab, _):
            switch tab {
            case .documentation: strings.panelDocumentation
            case .configuration: strings.panelConfiguration
            case .logs: strings.panelLog
            case .info, .unknown: strings.panelInfo
            }
        case .appOfRepository: strings.panelInfo
        case .installed, .info: strings.caption
        }
    }

    var body: some View {
        HAEmptyStateView(icon: .puzzleIcon, heading: name) {}
            .navigationTitle(name)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                host.presentUnavailable(name)
            }
    }
}

#Preview {
    NavigationStack {
        DashboardAppsUnavailableView(host: DashboardAppsPreviewFixtures.host(), route: .available)
    }
}
