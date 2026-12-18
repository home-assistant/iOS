import HADashboardUI
import Shared

extension EnergyRangePreset {
    /// What the preset is called in the energy dashboard's period picker.
    var title: String {
        let range = L10n.NativeHome.History.Range.self
        let date = L10n.NativeHome.Energy.Date.self
        return switch self {
        case .today: range.today
        case .yesterday: range.yesterday
        case .thisWeek: range.thisWeek
        case .thisMonth: range.thisMonth
        case .thisQuarter: date.thisQuarter
        case .thisYear: range.thisYear
        case .last7Days: range.last7Days
        case .last30Days: range.last30Days
        case .last365Days: date.last365Days
        case .last12Months: date.last12Months
        }
    }
}
