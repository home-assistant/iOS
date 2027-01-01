#if os(tvOS)
import SwiftUI

/// One of the energy cards, over the period of its collection.
struct TVEnergyCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvEnergyCollections) private var shared
    /// For a card that is on no page.
    @StateObject private var own = TVEnergyCollections()

    let card: HADashboardEnergyCard

    var body: some View {
        TVEnergyCollectionCardView(
            card: card,
            collection: (shared ?? own).collection(
                for: card.options.collectionKey,
                timeZone: context.presenter.timeZone
            )
        )
    }
}
#endif
