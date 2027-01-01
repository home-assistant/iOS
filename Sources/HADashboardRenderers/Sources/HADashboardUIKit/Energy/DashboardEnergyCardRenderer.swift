import SwiftUI

/// Draws the energy cards a dashboard places (`energy-distribution`, `energy-usage-graph`,
/// `energy-date-selection`…), as the energy dashboard draws them.
///
/// Those cards read the energy dashboard's preferences and statistics over a period the cards of
/// one collection share, which is what the host of the built-in pages reads for the energy page:
/// `HADashboardPanelsKit`'s `dashboardEnergyCards(host:)` sets one, over its energy page's
/// components and data. Without one, an energy card is said not to be available.
public struct DashboardEnergyCardRenderer {
    let draw: (HADashboardEnergyCard) -> AnyView

    public init(draw: @escaping (HADashboardEnergyCard) -> AnyView) {
        self.draw = draw
    }
}
