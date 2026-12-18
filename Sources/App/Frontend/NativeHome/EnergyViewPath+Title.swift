import HADashboardUI
import Shared

extension EnergyViewPath {
    /// What the tab of the view says: the frontend's `ui.panel.energy.title.<path>`.
    var title: String {
        let view = L10n.NativeHome.Energy.View.self
        return switch self {
        case .overview: view.summary
        case .electricity: view.electricity
        case .gas: view.gas
        case .water: view.water
        case .now: view.now
        case .setup: L10n.NativeHome.Energy.notSetUp
        }
    }
}
