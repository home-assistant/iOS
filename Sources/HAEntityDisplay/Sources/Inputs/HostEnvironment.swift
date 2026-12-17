import Foundation

/// What the frontend reads from the browser it runs in: the browser's own locale and time zone,
/// and the clock.
///
/// The frontend takes these from globals (`Intl`'s defaults and `new Date()`). Here they are a
/// value, so a test or a widget timeline can fix all three.
public struct HostEnvironment {
    /// The locale behind the `system` number, time and date formats.
    public var locale: Locale
    /// The time zone behind the `local` time zone preference. Date and time entities, which have
    /// no time zone, are read and written in it too.
    public var timeZone: TimeZone
    /// The current time, read whenever a relative time or a timer's remaining time is put in words.
    public var now: () -> Date

    public init(
        locale: Locale = .current,
        timeZone: TimeZone = .current,
        now: @escaping () -> Date = { Date() }
    ) {
        self.locale = locale
        self.timeZone = timeZone
        self.now = now
    }

    /// The device as it is now.
    public static var current: HostEnvironment { HostEnvironment() }
}
