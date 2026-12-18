import HADashboardUI
import Shared

/// How an event repeats, in words: "Weekly", "Monthly · Repeat interval: 2", or "Custom" for a
/// rule that says more.
enum NativeCalendarRepeatText {
    static func text(_ rrule: String?) -> String? {
        guard let rrule else {
            return nil
        }
        guard let repeating = CalendarRepeat(rrule: rrule), !CalendarRepeat.isRicher(rrule) else {
            return L10n.NativeHome.Calendar.repeatCustom
        }
        let frequency = name(of: repeating.frequency)
        return repeating.interval > 1
            ? "\(frequency) · \(L10n.NativeHome.Calendar.repeatInterval(repeating.interval))"
            : frequency
    }

    static func name(of frequency: CalendarRepeatFrequency) -> String {
        switch frequency {
        case .daily: L10n.NativeHome.Calendar.repeatDaily
        case .weekly: L10n.NativeHome.Calendar.repeatWeekly
        case .monthly: L10n.NativeHome.Calendar.repeatMonthly
        case .yearly: L10n.NativeHome.Calendar.repeatYearly
        }
    }
}
