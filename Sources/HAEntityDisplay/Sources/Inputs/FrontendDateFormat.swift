import Foundation

/// The order the user wants numeric dates in, the frontend's `DateFormat`
/// (`src/data/translation.ts`).
///
/// The raw values are what the server stores in the user's `language` data.
public enum FrontendDateFormat: String, CaseIterable, Hashable, Sendable {
    /// Follow the conventions of the user's language.
    case language
    /// Follow the conventions of the device.
    case system
    /// Day, month, year.
    case dmy = "DMY"
    /// Month, day, year.
    case mdy = "MDY"
    /// Year, month, day.
    case ymd = "YMD"
    /// A value this package does not know. It formats like `language`. The frontend has no branch
    /// for such a value and would print `undefined`, which is of no use to anyone.
    case unknown

    /// Maps what the server stores to a case, and anything unmapped to `unknown`.
    public init(serverValue: String) {
        self = Self(rawValue: serverValue) ?? .unknown
    }
}
