import Foundation
import HADashboardRuntimeKit

/// The automatic backups' time of day, between the server's `HH:mm:ss` and what a page shows.
enum DashboardBackupSchedule {
    /// The time the server holds, on the user's clock; `nil` when the system picks it.
    static func time(_ time: String?, presenter: DashboardEntityPresenter) -> String? {
        parts(time).map { presenter.timeText(hour: $0.hour, minute: $0.minute) }
    }

    /// A date today at the server's time, for a time picker.
    static func date(_ time: String?) -> Date? {
        parts(time).flatMap {
            Calendar.current.date(bySettingHour: $0.hour, minute: $0.minute, second: 0, of: Date())
        }
    }

    private static func parts(_ time: String?) -> (hour: Int, minute: Int)? {
        guard let parts = time?.split(separator: ":").compactMap({ Int($0) }), parts.count >= 2 else {
            return nil
        }
        return (parts[0], parts[1])
    }

    /// A picked time as the server holds it (`HH:mm:00`).
    static func time(of date: Date) -> String {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d:00", parts.hour ?? 0, parts.minute ?? 0)
    }

    /// `DEFAULT_OPTIMIZED_BACKUP_START_TIME`…`END_TIME` (`data/backup.ts`): between when the
    /// system backs up when left to pick.
    static func optimalRange(presenter: DashboardEntityPresenter) -> (start: String, end: String) {
        (presenter.timeText(hour: 4, minute: 45), presenter.timeText(hour: 5, minute: 45))
    }
}
