import Foundation
import HADashboardRuntimeKit

/// When a log entry was logged, as the logs write it (`formatSystemLogTime`): the time with seconds
/// for today, the date with it before.
struct DashboardLogTimeFormat {
    let presenter: DashboardEntityPresenter
    let now: Date

    func string(_ date: Date) -> String {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        if calendar.isDate(date, inSameDayAs: now) || date > now {
            return presenter.timeWithSecondsText(date)
        }
        return presenter.dateTimeWithSecondsText(date)
    }
}
