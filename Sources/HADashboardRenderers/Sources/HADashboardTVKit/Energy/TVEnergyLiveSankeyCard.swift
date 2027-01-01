#if os(tvOS)
import SwiftUI

/// The flow diagrams of this moment, which change as the live meters do.
struct TVEnergyLiveSankeyCard: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardEnergyCard

    init(card: HADashboardEnergyCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        TVEnergySankeyCard(content: TVSankeyContent(
            card: card,
            states: states,
            context: context,
            writer: TVEnergyWriter(context: context, metadata: [:], strings: strings.energy)
        ))
    }
}
#endif
