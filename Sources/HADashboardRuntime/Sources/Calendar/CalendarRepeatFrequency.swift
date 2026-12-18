import Foundation

/// How often an event repeats, as an `RRULE`'s `FREQ` names it.
public enum CalendarRepeatFrequency: String, CaseIterable, Sendable {
    case daily = "DAILY"
    case weekly = "WEEKLY"
    case monthly = "MONTHLY"
    case yearly = "YEARLY"
}
