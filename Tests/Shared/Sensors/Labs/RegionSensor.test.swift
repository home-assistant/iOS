import Foundation
import PromiseKit
@testable import Shared
import XCTest

class RegionSensorTests: LabsSensorTestCase {
    func testReportsTheTimeZoneWithItsOffset() throws {
        let lisbon = try XCTUnwrap(TimeZone(identifier: "Europe/Lisbon"))
        // Summer, when Lisbon is an hour ahead of UTC.
        let july = Date(timeIntervalSince1970: 1_783_000_000)
        Current.systemStatus.timeZone = { lisbon }
        Current.date = { july }

        let timeZone = try sensor(.timeZone, in: hang(RegionSensor(request: request).sensors()))

        XCTAssertEqual(timeZone.Name, "Time Zone")
        XCTAssertEqual(timeZone.State as? String, "Europe/Lisbon")
        XCTAssertEqual(timeZone.Attributes?["UTC Offset"] as? String, "+01:00")
        XCTAssertEqual(timeZone.Attributes?["Daylight Saving Time"] as? Bool, true)
        XCTAssertNotNil(timeZone.Attributes?["Abbreviation"] as? String)
    }

    func testReportsTheLocaleItsLanguageAndRegion() throws {
        Current.systemStatus.locale = { Locale(identifier: "pt_BR") }

        let locale = try sensor(.locale, in: hang(RegionSensor(request: request).sensors()))

        XCTAssertEqual(locale.Name, "Locale")
        XCTAssertEqual(locale.State as? String, "pt_BR")
        XCTAssertEqual(locale.Attributes?["Language"] as? String, "pt")
        XCTAssertEqual(locale.Attributes?["Region"] as? String, "BR")
        XCTAssertEqual(locale.Attributes?["Uses Metric System"] as? Bool, true)

        let us = RegionSensor.localeSensor(locale: Locale(identifier: "en_US"))
        XCTAssertEqual(us.Attributes?["Uses Metric System"] as? Bool, false)
    }

    func testUTCOffsetsAreSignedHoursAndMinutes() {
        XCTAssertEqual(RegionSensor.utcOffset(seconds: 0), "+00:00")
        XCTAssertEqual(RegionSensor.utcOffset(seconds: 19800), "+05:30")
        XCTAssertEqual(RegionSensor.utcOffset(seconds: -10800), "-03:00")
        XCTAssertEqual(RegionSensor.utcOffset(seconds: -12600), "-03:30")
    }
}
