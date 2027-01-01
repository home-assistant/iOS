import HADashboardUIKit
import SwiftUI

/// The page of a Marketplace address (``MarketplaceRoute``), to be pushed in a navigation stack or
/// to stand at its root: all the app needs to draw the panel.
public struct MarketplaceRouteView<Host: DashboardMarketplaceHost>: View {
    @ObservedObject private var host: Host
    private let route: MarketplaceRoute

    public init(route: MarketplaceRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        // Each arm erased: a view that switches over many pages asks more of the main thread's
        // stack than a phone has.
        switch route {
        case .discover:
            AnyView(DashboardMarketplacePage(host: host, tab: .discover))
        case let .browse(link):
            AnyView(DashboardMarketplacePage(host: host, tab: .browse, link: link))
        case let .installed(link):
            AnyView(DashboardMarketplacePage(host: host, tab: .installed, link: link))
        case let .repository(id):
            AnyView(DashboardMarketplaceRepositoryPage(host: host, source: .id(id)))
        case let .linkedRepository(fullName, type):
            AnyView(DashboardMarketplaceRepositoryPage(host: host, source: .link(fullName: fullName, type: type)))
        case .missingRepository:
            AnyView(DashboardMarketplaceRepositoryPage(host: host, source: .none))
        case .customRepositories:
            AnyView(DashboardMarketplaceCustomRepositoriesPage(host: host))
        case .unsupportedRedirect:
            AnyView(MarketplaceRedirectView(isIncomplete: false))
        case .incompleteRedirect:
            AnyView(MarketplaceRedirectView(isIncomplete: true))
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        MarketplaceRouteView(route: .browse(nil), host: host)
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}
