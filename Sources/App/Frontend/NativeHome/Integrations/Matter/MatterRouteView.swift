import HADashboardPanelsKit
import SwiftUI

/// The page of the Matter panel at a route.
struct MatterRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: MatterRoute
    @ObservedObject private var host: Host

    init(route: MatterRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .dashboard:
            MatterDashboardPage(host: host)
        case .add:
            MatterAddDeviceSheet(host: host, isPushed: true)
        case .options:
            MatterOptionsPage(host: host)
        case .visualization:
            MatterVisualizationPage(host: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        MatterRouteView(route: .dashboard, host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
