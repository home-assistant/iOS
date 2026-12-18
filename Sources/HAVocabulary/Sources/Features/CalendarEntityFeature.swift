import Foundation

/// What a calendar lets be done to its events, as its `supported_features` bits say
/// (`CalendarEntityFeature`).
public enum CalendarEntityFeature: Int, CaseIterable, Sendable {
    case createEvent = 1
    case deleteEvent = 2
    case updateEvent = 4

    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
