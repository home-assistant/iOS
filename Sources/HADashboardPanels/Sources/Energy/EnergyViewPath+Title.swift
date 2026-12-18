import HADashboardUI

extension EnergyViewPath {
    /// What the tab of the view says: the frontend's `ui.panel.energy.title.<path>`.
    func title(_ strings: DashboardPanelStrings) -> String {
        return switch self {
        case .overview: strings.energyViewSummary
        case .electricity: strings.energyViewElectricity
        case .gas: strings.energyViewGas
        case .water: strings.energyViewWater
        case .now: strings.energyViewNow
        case .setup: strings.energyNotSetUp
        }
    }
}
