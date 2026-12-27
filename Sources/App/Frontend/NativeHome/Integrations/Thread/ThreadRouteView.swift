import HADashboardPanelsKit
import SwiftUI

/// The page of the Thread panel at a route.
struct ThreadRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: ThreadRoute
    @ObservedObject private var host: Host

    init(route: ThreadRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case let .dashboard(configEntryId):
            ThreadDashboardPage(host: host, configEntryId: configEntryId)
        case let .networkInfo(datasetId, _):
            ThreadNetworkInfoPage(host: host, datasetId: datasetId)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ThreadRouteView(route: .dashboard(configEntryId: nil), host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
