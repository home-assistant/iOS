import HADashboardRuntime
import Shared

extension HistoryRange {
    /// What the range is called in the history and logbook pages' menu.
    var title: String {
        switch self {
        case .lastHour: L10n.NativeHome.History.Range.lastHour
        case .last24Hours: L10n.NativeHome.History.Range.last24Hours
        case .today: L10n.NativeHome.History.Range.today
        case .yesterday: L10n.NativeHome.History.Range.yesterday
        case .thisWeek: L10n.NativeHome.History.Range.thisWeek
        case .thisMonth: L10n.NativeHome.History.Range.thisMonth
        case .thisYear: L10n.NativeHome.History.Range.thisYear
        case .last12Hours: L10n.NativeHome.History.Range.last12Hours
        case .last7Days: L10n.NativeHome.History.Range.last7Days
        case .last30Days: L10n.NativeHome.History.Range.last30Days
        }
    }
}
