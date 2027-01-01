import HADashboardUIKit
import SwiftUI

/// The page of a repository (`ha-marketplace-repository-dashboard`): where it stands and what to do
/// next, who made it, how it is doing and its README.
struct DashboardMarketplaceRepositoryPage<Host: DashboardMarketplaceHost>: View {
    @ObservedObject private var host: Host
    private let source: MarketplaceRepositorySource

    init(host: Host, source: MarketplaceRepositorySource) {
        self.host = host
        self.source = source
    }

    var body: some View {
        MarketplaceGate(host: host) { model in
            MarketplaceRepositoryView(model: model, source: source)
        }
    }
}

#Preview("Installed") {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        DashboardMarketplaceRepositoryPage(host: host, source: .id("solar-forecast"))
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}

#Preview("Not found") {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        DashboardMarketplaceRepositoryPage(host: host, source: .none)
    }
    .environmentObject(host.context)
}
