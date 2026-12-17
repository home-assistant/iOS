import Foundation

/// A port of the frontend's `src/common/datetime/resolve-time-zone.ts`.
public enum TimeZoneResolution {
    /// The name of the device's time zone, the frontend's `LOCAL_TIME_ZONE`.
    public static func localTimeZone(host: HostEnvironment = .current) -> String {
        host.timeZone.identifier
    }

    /// Picks the time zone a date is written in from the user's profile option: the device's for
    /// `local`, the server's for anything else.
    public static func resolveTimeZone(
        _ option: FrontendTimeZone,
        _ serverTimeZone: String,
        host: HostEnvironment = .current
    ) -> String {
        option == .local ? localTimeZone(host: host) : serverTimeZone
    }

    /// The resolved time zone as Foundation's. A server time zone Foundation does not know reads
    /// as the device's, where a browser would refuse to format at all.
    static func timeZone(_ locale: FrontendLocale, _ config: ServerConfiguration, host: HostEnvironment) -> TimeZone {
        if locale.timeZone == .local {
            return host.timeZone
        }
        return TimeZone(identifier: config.timeZone) ?? host.timeZone
    }
}
