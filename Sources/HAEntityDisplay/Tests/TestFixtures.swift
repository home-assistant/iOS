import Foundation
import HAEntityDisplay

/// What the frontend's tests share: its demo configuration and the mock `localize` most of them
/// use.
enum TestFixtures {
    /// `demoConfig` of the frontend's `src/fake_data/demo_config.ts`, as far as it is read.
    static let demoConfig = ServerConfiguration(
        timeZone: "America/Los_Angeles",
        unitSystem: ServerUnitSystem(units: [
            "length": "km",
            "mass": "kg",
            "temperature": "°C",
            "volume": "L",
            "pressure": "Pa",
            "wind_speed": "m/s",
            "accumulated_precipitation": "mm",
        ])
    )

    /// A `localize` that answers every key with the key itself, so a test can tell which key was
    /// asked for.
    static let echoLocalize = FrontendLocalization(backend: { $0 }, frontend: { $0.rawValue })

    /// A `localize` with no translation for anything from the server. The frontend's own strings
    /// are in English.
    static let noLocalize = FrontendLocalization(backend: { _ in nil })

    /// A `localize` that only knows the given server keys.
    static func localize(_ translations: [String: String]) -> FrontendLocalization {
        FrontendLocalization(backend: { translations[$0] })
    }

    /// A locale given as only its language, what the frontend's tests write as
    /// `{ language: "en" } as FrontendLocaleData`: every other field is a value the code has no
    /// case for.
    static func languageOnlyLocale(_ language: String) -> FrontendLocale {
        FrontendLocale(
            language: language,
            numberFormat: .unknown,
            timeFormat: .unknown,
            dateFormat: .unknown,
            timeZone: .unknown,
            firstWeekday: .unknown
        )
    }

    /// `new Date(year, monthIndex, day, hours, minutes, seconds, ms)` in the tests' UTC.
    static func date(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int = 0,
        _ minute: Int = 0,
        _ second: Int = 0,
        milliseconds: Int = 0
    ) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let components = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second)
        return (calendar.date(from: components) ?? Date(timeIntervalSince1970: 0))
            .addingTimeInterval(Double(milliseconds) / 1000)
    }

    /// `new Date("2021-02-03T11:22:00+00:00")`
    static func date(iso: String) -> Date {
        ISO8601DateFormatter().date(from: iso) ?? Date(timeIntervalSince1970: 0)
    }
}
