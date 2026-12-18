import Foundation

/// Which occurrences of a repeating event an edit or a removal is about (`RecurrenceRange`).
public enum CalendarRecurrenceRange: String, CaseIterable, Sendable {
    case thisEvent = ""
    case thisAndFuture = "THISANDFUTURE"
}
