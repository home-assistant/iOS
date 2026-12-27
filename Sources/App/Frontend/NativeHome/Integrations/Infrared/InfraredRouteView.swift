import HADashboardPanelsKit
import SwiftUI

/// The page of the infrared panel at a route.
struct InfraredRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: InfraredRoute
    @ObservedObject private var host: Host

    init(route: InfraredRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .dashboard:
            InfraredDashboardPage(host: host)
        case .devices:
            InfraredDevicesPage(host: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        InfraredRouteView(route: .dashboard, host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
