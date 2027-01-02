import HADashboardRuntimeKit
import HADashboardUIKit

extension HistoryRange {
    /// What the range is called in the history and logbook pages' menu.
    func title(_ strings: DashboardPanelStrings) -> String {
        switch self {
        case .lastHour: strings.historyRangeLastHour
        case .last24Hours: strings.historyRangeLast24Hours
        case .today: strings.historyRangeToday
        case .yesterday: strings.historyRangeYesterday
        case .thisWeek: strings.historyRangeThisWeek
        case .thisMonth: strings.historyRangeThisMonth
        case .thisYear: strings.historyRangeThisYear
        case .last12Hours: strings.historyRangeLast12Hours
        case .last7Days: strings.historyRangeLast7Days
        case .last30Days: strings.historyRangeLast30Days
        }
    }
}
