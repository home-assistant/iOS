import CallKit
import EventKit
import Foundation
import PromiseKit
@testable import Shared
import XCTest

/// The real readings behind the Labs sensors, which a simulator can answer without any access granted.
class SystemStatusWrapperTests: XCTestCase {
    func testTheDeviceReadingsAnswer() {
        let status = SystemStatusWrapper()

        _ = status.thermalState()
        XCTAssertEqual(status.timeZone(), TimeZone.current)
        XCTAssertEqual(status.locale(), Locale.current)
        _ = status.networkPath()
        _ = status.isCalendarAuthorized()
        _ = status.phoneCalls()
    }

    func testTheCalendarIsEmptyWithoutAccess() {
        let status = SystemStatusWrapper()
        guard !status.isCalendarAuthorized() else { return }
        let now = Date()
        XCTAssertNil(status.nextCalendarEvent(now, now.addingTimeInterval(3600)))
    }

    func testTheMusicPlayerCanBeReadOnTheMainThread() {
        let item = SystemStatusWrapper().nowPlaying()
        XCTAssertFalse(item.playbackState.isEmpty)
    }

    func testAccessFollowsTheAuthorizationStatus() {
        let status = SystemStatusWrapper()

        status.calendarAuthorizationStatus = { .authorized }
        XCTAssertTrue(status.isCalendarAuthorized())
        status.calendarAuthorizationStatus = { .denied }
        XCTAssertFalse(status.isCalendarAuthorized())

        status.mediaLibraryAuthorizationStatus = { .authorized }
        XCTAssertTrue(status.isMediaLibraryAuthorized())
        status.mediaLibraryAuthorizationStatus = { .notDetermined }
        XCTAssertFalse(status.isMediaLibraryAuthorized())
    }

    func testTheNextEventSkipsAllDayAndFinishedOnes() {
        let store = EKEventStore()
        let now = Date(timeIntervalSince1970: 1_783_000_000)
        func event(_ title: String, start: TimeInterval, end: TimeInterval, allDay: Bool = false) -> EKEvent {
            let event = EKEvent(eventStore: store)
            event.title = title
            event.startDate = now.addingTimeInterval(start)
            event.endDate = now.addingTimeInterval(end)
            event.isAllDay = allDay
            return event
        }
        let later = event("Later", start: 7200, end: 9000)
        later.location = "Office"

        let next = SystemStatusWrapper.nextEvent(
            in: [
                later,
                event("Finished", start: -7200, end: -3600),
                event("Holiday", start: -60, end: 86400, allDay: true),
                event("Soon", start: 600, end: 1200),
            ],
            now: now
        )

        XCTAssertEqual(next, CalendarEventSummary(
            title: "Soon",
            start: now.addingTimeInterval(600),
            end: now.addingTimeInterval(1200)
        ))
        XCTAssertEqual(SystemStatusWrapper.nextEvent(in: [later], now: now)?.location, "Office")
        XCTAssertNil(SystemStatusWrapper.nextEvent(in: [], now: now))
    }

    func testCallKitCallsMapToStatesAndChangesAreAnnounced() throws {
        // CallKit has no public way to make a call; one built bare reads as a call that never connected.
        let call = try XCTUnwrap(class_createInstance(CXCall.self, 0) as? CXCall)
        XCTAssertEqual(PhoneCallObserver.states(of: [call]), [.ringing])

        let observer = PhoneCallObserver()
        let announced = expectation(forNotification: PhoneCallObserver.didChangeNotification, object: observer)
        observer.callObserver(CXCallObserver(), callChanged: call)
        wait(for: [announced], timeout: 1)
    }
}
