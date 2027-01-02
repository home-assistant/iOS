import HADashboardUIKit
import SwiftUI

/// The Marketplace's dashboard (`ha-marketplace-dashboard`): its Discover, Browse and Installed tabs.
struct DashboardMarketplacePage<Host: DashboardMarketplaceHost>: View {
    @ObservedObject private var host: Host
    private let tab: MarketplaceTab
    private let link: MarketplaceBrowseLink?

    init(host: Host, tab: MarketplaceTab, link: MarketplaceBrowseLink? = nil) {
        self.host = host
        self.tab = tab
        self.link = link
    }

    var body: some View {
        MarketplaceGate(host: host) { model in
            MarketplaceDashboardView(model: model, tab: tab, link: link)
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        DashboardMarketplacePage(host: host, tab: .discover)
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}
