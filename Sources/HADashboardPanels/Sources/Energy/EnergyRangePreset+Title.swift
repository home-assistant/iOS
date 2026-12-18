import HADashboardUI

extension EnergyRangePreset {
    /// What the preset is called in the energy dashboard's period picker.
    func title(_ strings: DashboardPanelStrings) -> String {
        return switch self {
        case .today: strings.historyRangeToday
        case .yesterday: strings.historyRangeYesterday
        case .thisWeek: strings.historyRangeThisWeek
        case .thisMonth: strings.historyRangeThisMonth
        case .thisQuarter: strings.energyDateThisQuarter
        case .thisYear: strings.historyRangeThisYear
        case .last7Days: strings.historyRangeLast7Days
        case .last30Days: strings.historyRangeLast30Days
        case .last365Days: strings.energyDateLast365Days
        case .last12Months: strings.energyDateLast12Months
        }
    }
}
