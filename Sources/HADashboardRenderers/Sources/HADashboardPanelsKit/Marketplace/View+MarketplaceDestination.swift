import HADashboardUIKit
import SwiftUI

public extension View {
    /// Resolves the settings addresses the Marketplace's pages push to its own pages. An app that
    /// has more pages gives every address its page there itself, with ``MarketplaceRoute`` for these.
    func marketplaceDestination(host: some DashboardMarketplaceHost) -> some View {
        environment(\.dashboardConfigDestination, DashboardConfigDestination { path in
            MarketplaceRoute(address: path).map { route in
                AnyView(MarketplaceRouteView(route: route, host: host).modifier(host.surroundings()))
            }
        })
    }
}
