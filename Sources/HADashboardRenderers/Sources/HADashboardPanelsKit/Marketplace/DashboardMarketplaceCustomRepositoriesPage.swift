import HADashboardUIKit
import SwiftUI

/// The repositories that were added from a link (`ha-marketplace-custom-repositories`): each leads
/// to its page and is removed after asking, unless it is installed; and the way to add one.
struct DashboardMarketplaceCustomRepositoriesPage<Host: DashboardMarketplaceHost>: View {
    @ObservedObject private var host: Host

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        MarketplaceGate(host: host) { model in
            MarketplaceCustomRepositoriesView(model: model)
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        DashboardMarketplaceCustomRepositoriesPage(host: host)
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}
