import HAModels
@testable import HomeAssistant
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing

struct KioskScreensaverViewTests {
    @Test(arguments: [
        (0, "en_GB", false, "00:03"),
        (0, "en_GB", true, "00:03:07"),
        (9, "es_ES", false, "09:03"),
        (9, "de_DE", true, "09:03:07"),
        (15, "en_GB", false, "15:03"),
        (0, "en_US", false, "12:03"),
        (9, "en_US", false, "9:03"),
        (9, "en_US", true, "9:03:07"),
    ])
    func clockPadsTheHourOnlyOnA24HourClock(
        hour: Int,
        localeIdentifier: String,
        showSeconds: Bool,
        expected: String
    ) throws {
        let timeZone = try #require(TimeZone(identifier: "UTC"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let date = try #require(calendar.date(from: DateComponents(
            year: 2026,
            month: 1,
            day: 5,
            hour: hour,
            minute: 3,
            second: 7
        )))

        let text = KioskScreensaverView.timeText(
            for: date,
            showSeconds: showSeconds,
            locale: Locale(identifier: localeIdentifier),
            timeZone: timeZone
        )

        let digits = String(text.prefix { $0.isNumber || $0 == ":" })
        #expect(digits == expected)
    }

    /// Dim mode is a translucent black cover over the whole display, edge to edge. The clock mode
    /// shows the live time, so it is the dim mode that can be pinned to an image.
    @MainActor @Test func dimModeCoversTheDisplay() async throws {
        guard #available(iOS 18.0, *) else { return }

        var settings = KioskScreensaverSettings()
        settings.mode = .dim
        settings.dimLevel = 0.5

        assertLightDarkSnapshots(
            of: AnyView(
                ZStack {
                    Color.white
                    KioskScreensaverView(settings: settings, onWake: {})
                }
            ),
            layout: .fixed(width: 200, height: 120),
            named: "screensaver-dim"
        )
    }
}
