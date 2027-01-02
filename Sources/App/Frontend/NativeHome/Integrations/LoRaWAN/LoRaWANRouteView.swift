import HADashboardPanelsKit
import SwiftUI

/// The page of the LoRaWAN panel at a route.
struct LoRaWANRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: LoRaWANRoute
    @ObservedObject private var host: Host

    init(route: LoRaWANRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .overview:
            LoRaWANOverviewPage(host: host)
        case .connections:
            LoRaWANConnectionsPage(host: host)
        case let .devices(connection, isGroupedByConnection):
            LoRaWANDevicesPage(host: host, connection: connection, isGroupedByConnection: isGroupedByConnection)
        case .topology:
            LoRaWANTopologyPage(host: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        LoRaWANRouteView(route: .overview, host: host)
    }
    .environmentObject(host.context)
}
