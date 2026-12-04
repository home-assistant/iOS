#if os(iOS)
import Foundation

/// The parts of a calendar event the next calendar event sensor reports.
public struct CalendarEventSummary: Equatable {
    public var title: String
    public var start: Date
    public var end: Date
    public var location: String?
    public var calendarName: String?

    public init(title: String, start: Date, end: Date, location: String? = nil, calendarName: String? = nil) {
        self.title = title
        self.start = start
        self.end = end
        self.location = location
        self.calendarName = calendarName
    }
}
#endif
