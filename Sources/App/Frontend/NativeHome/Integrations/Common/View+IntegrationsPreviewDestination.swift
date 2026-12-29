import HADashboardPanelsKit
import SwiftUI

extension View {
    /// Makes the rows that lead to a page of the integrations' panels push it, drawn on `host`:
    /// what a host that takes every protocol does, for previews, tests and the demo.
    func integrationsDestination(host: some DashboardIntegrationsHost) -> some View {
        environment(\.dashboardConfigDestination, DashboardConfigDestination { path in
            IntegrationsRoute(address: path).map { route in
                AnyView(IntegrationsRouteView(route: route, host: host).modifier(host.surroundings()))
            }
        })
    }
}
