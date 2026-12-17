import Foundation

/// The day the user's week starts on, the frontend's `FirstWeekday` (`src/data/translation.ts`).
///
/// The raw values are what the server stores in the user's `language` data. Relative times read
/// it: whether a date five days back is "5 days ago" or "last week" depends on where weeks start.
public enum FrontendFirstWeekday: String, CaseIterable, Hashable, Sendable {
    /// Follow the conventions of the user's language.
    case language
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday
    /// A value this package does not know. It reads as `monday`, which is what the frontend's
    /// `firstWeekdayIndex` falls back to.
    case unknown

    /// Maps what the server stores to a case, and anything unmapped to `unknown`.
    public init(serverValue: String) {
        self = Self(rawValue: serverValue) ?? .unknown
    }

    /// The index of the day in a week that starts on Sunday (`0`), as the frontend's
    /// `WEEKDAYS_LONG` orders them, or `nil` for `language` and `unknown`.
    var weekdayIndex: Int? {
        switch self {
        case .sunday: return 0
        case .monday: return 1
        case .tuesday: return 2
        case .wednesday: return 3
        case .thursday: return 4
        case .friday: return 5
        case .saturday: return 6
        case .language, .unknown: return nil
        }
    }
}
