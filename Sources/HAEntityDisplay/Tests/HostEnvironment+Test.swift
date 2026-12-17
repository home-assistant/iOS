import Foundation
import HAEntityDisplay

extension HostEnvironment {
    /// The host the frontend's own tests run on: an English browser in UTC (`TZ: "Etc/UTC"` in
    /// `test/vitest.config.ts`).
    static var test: HostEnvironment {
        test(now: Date())
    }

    static func test(now: Date, timeZone: String = "UTC", locale: String = "en-US") -> HostEnvironment {
        HostEnvironment(
            locale: Locale(identifier: locale),
            timeZone: TimeZone(identifier: timeZone) ?? .gmt,
            now: { now }
        )
    }
}
