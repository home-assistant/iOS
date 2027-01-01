import HADashboardUIKit

/// How an event repeats, in words: "Weekly", "Monthly · Repeat interval: 2", or "Custom" for a
/// rule that says more.
enum DashboardCalendarRepeatText {
    static func text(_ rrule: String?, strings: DashboardPanelStrings) -> String? {
        guard let rrule else {
            return nil
        }
        guard let repeating = CalendarRepeat(rrule: rrule), !CalendarRepeat.isRicher(rrule) else {
            return strings.calendarRepeatCustom
        }
        let frequency = name(of: repeating.frequency, strings: strings)
        return repeating.interval > 1
            ? "\(frequency) · \(strings.calendarRepeatInterval(repeating.interval))"
            : frequency
    }

    static func name(of frequency: CalendarRepeatFrequency, strings: DashboardPanelStrings) -> String {
        switch frequency {
        case .daily: strings.calendarRepeatDaily
        case .weekly: strings.calendarRepeatWeekly
        case .monthly: strings.calendarRepeatMonthly
        case .yearly: strings.calendarRepeatYearly
        }
    }
}
