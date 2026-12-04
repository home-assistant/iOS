import Foundation
import PromiseKit
@testable import Shared
import XCTest

class NextCalendarEventSensorTests: LabsSensorTestCase {
    private let now = Date(timeIntervalSince1970: 1_783_000_000)

    override func setUp() {
        super.setUp()
        Current.date = { [now] in now }
    }

    func testWaitsForCalendarAccess() throws {
        Current.systemStatus.isCalendarAuthorized = { false }
        Current.systemStatus.nextCalendarEvent = { _, _ in
            XCTFail("read without access")
            return nil
        }

        let event = try hang(NextCalendarEventSensor(request: request).sensors())[0]

        XCTAssertEqual(event.UniqueID, "next_calendar_event")
        XCTAssertEqual(event.Name, "Next Calendar Event")
        XCTAssertEqual(event.DeviceClass?.rawValue, "timestamp")
        XCTAssertEqual(event.State as? String, "unavailable")
    }

    func testNothingIsReadWhileTheSensorIsOff() throws {
        disable(.nextCalendarEvent)
        Current.systemStatus.isCalendarAuthorized = { true }
        Current.systemStatus.nextCalendarEvent = { _, _ in
            XCTFail("read while off")
            return nil
        }

        let event = try hang(NextCalendarEventSensor(request: request).sensors())[0]

        XCTAssertEqual(event.UniqueID, "next_calendar_event")
        XCTAssertEqual(event.State as? String, "unavailable")
    }

    func testReportsTheNextEventOverTheComingWeek() throws {
        var window: (Date, Date)?
        Current.systemStatus.isCalendarAuthorized = { true }
        Current.systemStatus.nextCalendarEvent = { [now] start, end in
            window = (start, end)
            return CalendarEventSummary(
                title: "Dentist",
                start: now.addingTimeInterval(3600),
                end: now.addingTimeInterval(5400),
                location: "Rua Augusta",
                calendarName: "Home"
            )
        }

        let event = try hang(NextCalendarEventSensor(request: request).sensors())[0]

        XCTAssertEqual(window?.0, now)
        XCTAssertEqual(window?.1, now.addingTimeInterval(7 * 24 * 60 * 60))
        XCTAssertEqual(event.State as? String, "2026-07-02T14:46:40Z")
        XCTAssertEqual(event.Attributes?["Title"] as? String, "Dentist")
        XCTAssertEqual(event.Attributes?["End"] as? String, "2026-07-02T15:16:40Z")
        XCTAssertEqual(event.Attributes?["In Progress"] as? Bool, false)
        XCTAssertEqual(event.Attributes?["Location"] as? String, "Rua Augusta")
        XCTAssertEqual(event.Attributes?["Calendar"] as? String, "Home")
    }

    func testAnEventUnderWayIsInProgress() {
        let event = NextCalendarEventSensor.sensor(
            for: CalendarEventSummary(
                title: "Standup",
                start: now.addingTimeInterval(-60),
                end: now.addingTimeInterval(600)
            ),
            now: now
        )

        XCTAssertEqual(event.Attributes?["In Progress"] as? Bool, true)
        XCTAssertNil(event.Attributes?["Location"])
        XCTAssertNil(event.Attributes?["Calendar"])
    }

    func testNoEventIsUnknown() {
        let event = NextCalendarEventSensor.sensor(for: nil, now: now)

        XCTAssertEqual(event.State as? String, "unknown")
        XCTAssertEqual(event.Attributes?.isEmpty, true)
    }

    func testTheRealCalendarCanBeAskedAbout() {
        let status = SystemStatusWrapper()
        if status.isCalendarAuthorized() {
            _ = status.nextCalendarEvent(now, now.addingTimeInterval(60))
        }
    }
}
