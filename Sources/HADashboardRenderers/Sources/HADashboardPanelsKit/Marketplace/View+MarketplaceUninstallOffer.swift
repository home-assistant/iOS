import HADashboardUIKit
import SwiftUI

public extension View {
    /// Offers to uninstall an integration of the Marketplace after its last config entry was
    /// deleted, where the host has a Marketplace (``DashboardMarketplaceHost``).
    ///
    /// - Parameter deletedDomain: The integration an entry of was deleted; cleared once it is read.
    func marketplaceUninstallOffer(
        host: some DashboardPanelsHost,
        deletedDomain: Binding<String?>
    ) -> some View {
        background {
            if let host = host as? any DashboardMarketplaceHost {
                marketplaceOffer(host: host, deletedDomain: deletedDomain)
            }
        }
    }
}

@MainActor
private func marketplaceOffer(host: some DashboardMarketplaceHost, deletedDomain: Binding<String?>) -> AnyView {
    AnyView(MarketplaceUninstallOffer(host: host, deletedDomain: deletedDomain))
}
