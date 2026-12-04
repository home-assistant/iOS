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
}
