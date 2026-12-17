import Foundation

/// Whether the user wants a 12 or a 24 hour clock, the frontend's `TimeFormat`
/// (`src/data/translation.ts`).
///
/// The raw values are what the server stores in the user's `language` data.
public enum FrontendTimeFormat: String, CaseIterable, Hashable, Sendable {
    /// Follow the conventions of the user's language.
    case language
    /// Follow the conventions of the device.
    case system
    /// A 12 hour clock with AM and PM.
    case amPm = "12"
    /// A 24 hour clock.
    case twentyFour = "24"
    /// A value this package does not know. It reads as a 24 hour clock, which is what the frontend's
    /// `useAmPm` answers for any value that is not `12`, `language` or `system`.
    case unknown

    /// Maps what the server stores to a case, and anything unmapped to `unknown`.
    public init(serverValue: String) {
        self = Self(rawValue: serverValue) ?? .unknown
    }
}
