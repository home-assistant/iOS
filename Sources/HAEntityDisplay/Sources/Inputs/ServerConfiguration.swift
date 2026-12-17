import Foundation

/// What this package reads from the server's configuration, the frontend's `hass.config`.
public struct ServerConfiguration: Hashable, Sendable {
    /// The IANA name of the server's time zone, such as `Europe/Amsterdam`. Dates are written in it
    /// when the user's profile says `server`.
    public var timeZone: String
    public var unitSystem: ServerUnitSystem

    public init(timeZone: String, unitSystem: ServerUnitSystem = ServerUnitSystem()) {
        self.timeZone = timeZone
        self.unitSystem = unitSystem
    }
}
