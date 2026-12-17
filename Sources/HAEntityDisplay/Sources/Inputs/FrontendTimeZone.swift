import Foundation

/// Which time zone the user wants dates and times in, the frontend's `TimeZone`
/// (`src/data/translation.ts`).
///
/// The raw values are what the server stores in the user's `language` data.
public enum FrontendTimeZone: String, CaseIterable, Hashable, Sendable {
    /// The time zone of the device.
    case local
    /// The time zone of the Home Assistant server.
    case server
    /// A value this package does not know. It reads as `server`, which is what the frontend's
    /// `resolveTimeZone` picks for any value that is not `local`.
    case unknown

    /// Maps what the server stores to a case, and anything unmapped to `unknown`.
    public init(serverValue: String) {
        self = Self(rawValue: serverValue) ?? .unknown
    }
}
