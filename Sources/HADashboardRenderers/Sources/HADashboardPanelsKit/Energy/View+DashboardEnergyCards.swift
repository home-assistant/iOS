import HADashboardUIKit
import SwiftUI

public extension View {
    /// Draws the energy cards of the dashboards inside as the energy page draws them, from what
    /// `host` reads for it (the energy preferences and statistics), each over the period of its
    /// collection (`collection_key`), which an `energy-date-selection` card moves.
    ///
    /// Without it, a dashboard's energy cards are said not to be available.
    func dashboardEnergyCards(host: some DashboardPanelsHost) -> some View {
        modifier(DashboardEnergyCardsModifier(host: host))
    }
}

/// Hands the dashboards inside what draws their energy cards, and keeps their collections.
private struct DashboardEnergyCardsModifier<Host: DashboardPanelsHost>: ViewModifier {
    @StateObject private var collections = DashboardEnergyCollections()
    let host: Host

    func body(content: Content) -> some View {
        let collections = collections
        let host = host
        content.environment(\.dashboardEnergyCards, DashboardEnergyCardRenderer { card in
            AnyView(DashboardEnergyDashboardCard(
                card: card,
                host: host,
                collection: collections.collection(
                    for: card.options.collectionKey,
                    timeZone: host.context.presenter.timeZone
                )
            ))
        })
    }
}
