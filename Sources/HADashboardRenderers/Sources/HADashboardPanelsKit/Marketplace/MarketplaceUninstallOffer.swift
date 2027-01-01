import HADashboardUIKit
import SwiftUI

/// Nothing to see: what stands behind a page that deletes config entries, to ask from.
struct MarketplaceUninstallOffer<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @StateObject private var model: MarketplaceUninstallOfferModel<Host>
    @Binding private var deletedDomain: String?

    init(host: Host, deletedDomain: Binding<String?>) {
        self._model = StateObject(wrappedValue: MarketplaceUninstallOfferModel(host: host))
        self._deletedDomain = deletedDomain
    }

    var body: some View {
        Color.clear
            .onChange(of: deletedDomain) { domain in
                guard let domain else {
                    return
                }
                deletedDomain = nil
                Task { await model.offer(domain: domain, strings: strings) }
            }
            .integrationConfirmation($model.question)
            .integrationError($model.error)
    }
}

#Preview {
    MarketplaceUninstallOffer(
        host: DashboardMarketplacePreviewFixtures.host(),
        deletedDomain: .constant("solar_forecast_plus")
    )
}
