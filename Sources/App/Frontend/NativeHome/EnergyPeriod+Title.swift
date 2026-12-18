import HADashboardUI
import Shared

extension EnergyPeriod {
    var title: String {
        switch self {
        case .day: L10n.NativeHome.Energy.Period.day
        case .week: L10n.NativeHome.Energy.Period.week
        case .month: L10n.NativeHome.Energy.Period.month
        case .year: L10n.NativeHome.Energy.Period.year
        }
    }
}
