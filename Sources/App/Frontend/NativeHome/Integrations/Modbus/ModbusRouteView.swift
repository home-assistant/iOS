import HADashboardPanelsKit
import SwiftUI

/// The page of the Modbus panel at a route.
struct ModbusRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: ModbusRoute
    @ObservedObject private var host: Host

    init(route: ModbusRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .dashboard:
            ModbusDashboardPage(host: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ModbusRouteView(route: .dashboard, host: host)
    }
    .environmentObject(host.context)
}
