import HADashboardPanelsKit
import SwiftUI

/// The page of the Serial panel at a route.
struct SerialRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: SerialRoute
    @ObservedObject private var host: Host

    init(route: SerialRoute, host: Host) {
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
        SerialRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
