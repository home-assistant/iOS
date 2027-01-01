import Foundation
@testable import HADashboardPanelsKit
import HADashboardRuntimeKit
import Testing

struct DashboardLogTimeFormatTests {
    /// 2026-01-15, 23:30 in UTC: already the next day in Tokyo.
    private let logged = Date(timeIntervalSince1970: 1_768_519_800)

    private func string(now: Date, timeZone: String, clock: String = "12") -> String {
        let presenter = DashboardEntityPresenter(
            hass: HomeAssistantSnapshot(),
            strings: DashboardStrings(),
            describer: DashboardEntityDescriber(),
            wording: DashboardWording(
                userData: ["language": "en", "time_format": .string(clock), "time_zone": "server"],
                timeZone: timeZone
            )
        )
        return DashboardLogTimeFormat(presenter: presenter, now: now)
            .string(logged)
            .replacingOccurrences(of: "\u{202F}", with: " ")
    }

    @Test func theTimeIsWrittenInTheZone() {
        let now = logged.addingTimeInterval(600)
        #expect(string(now: now, timeZone: "UTC") == "11:30:00 PM")
        #expect(string(now: now, timeZone: "Asia/Tokyo") == "8:30:00 AM")
    }

    @Test func theTimeIsWrittenOnTheProfilesClock() {
        #expect(string(now: logged.addingTimeInterval(600), timeZone: "UTC", clock: "24") == "23:30:00")
    }

    @Test func theDateIsWrittenOnceTheDayIsOverInTheZone() {
        let now = logged.addingTimeInterval(3600)
        #expect(string(now: now, timeZone: "UTC") == "January 15, 2026 at 11:30:00 PM")
        #expect(string(now: now, timeZone: "Asia/Tokyo") == "8:30:00 AM")
    }
}
