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
        case .dashboard:
            HAEmptyStateView(icon: .alertCircleOutlineIcon)
        }
    }
}

#Preview {
    NavigationStack {
        LoRaWANRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
