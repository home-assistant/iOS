import HADashboardUIKit
import SwiftUI

public extension View {
    /// Leads the rows of the Apps pages to the pages the kit draws, as the app's router does: for
    /// previews, tests and the demo.
    func appsDestination(host: some DashboardAppsHost) -> some View {
        environment(\.dashboardConfigDestination, DashboardConfigDestination { path in
            AppsRoute(address: path).flatMap { route in
                route.hasPage ? AnyView(AppsRouteView(route: route, host: host).modifier(host.surroundings())) : nil
            }
        })
    }
}
