import Foundation
@testable import HomeAssistant
import UIKit
import XCTest

@MainActor
final class WebViewReconnectManagerTests: XCTestCase {
    func testSchedulesReconnectsUsingBackoffDelays() {
        let scheduler = RecordingScheduler()
        var reconnectCount = 0
        let sut = WebViewReconnectManager(
            isAppActive: { true },
            scheduleTimer: scheduler.schedule(delay:action:)
        )

        sut.start {
            reconnectCount += 1
        }

        XCTAssertEqual(scheduler.scheduledDelays, [10])

        scheduler.fireLast()
        XCTAssertEqual(reconnectCount, 1)
        XCTAssertEqual(scheduler.scheduledDelays, [10, 30])

        scheduler.fireLast()
        XCTAssertEqual(reconnectCount, 2)
        XCTAssertEqual(scheduler.scheduledDelays, [10, 30, 60])

        scheduler.fireLast()
        XCTAssertEqual(reconnectCount, 3)
        XCTAssertEqual(scheduler.scheduledDelays, [10, 30, 60, 600])

        scheduler.fireLast()
        XCTAssertEqual(reconnectCount, 4)
        XCTAssertEqual(scheduler.scheduledDelays, [10, 30, 60, 600, 600])
    }

    /// Without a check of the caller's own, reconnecting waits for the app to be in front.
    func testReconnectsWhileTheAppIsActiveByDefault() {
        let scheduler = RecordingScheduler()
        var reconnectCount = 0
        let sut = WebViewReconnectManager(scheduleTimer: scheduler.schedule(delay:action:))
        sut.start { reconnectCount += 1 }

        scheduler.fireLast()

        XCTAssertEqual(reconnectCount, UIApplication.shared.applicationState == .active ? 1 : 0)
        sut.stop()
    }

    /// The real timer fires the reconnect after the configured delay, and stopping invalidates the next one.
    func testTheDefaultTimerReconnectsAfterTheDelay() {
        let reconnected = expectation(description: "reconnected")
        let sut = WebViewReconnectManager(
            configuration: .init(delays: [0.01, 60]),
            isAppActive: { true }
        )

        sut.start {
            reconnected.fulfill()
        }

        wait(for: [reconnected], timeout: 30)
        sut.stop()
    }

    func testStopResetsBackoff() {
        let scheduler = RecordingScheduler()
        let sut = WebViewReconnectManager(
            isAppActive: { true },
            scheduleTimer: scheduler.schedule(delay:action:)
        )

        sut.start {}
        scheduler.fireLast()
        sut.stop()
        sut.start {}

        XCTAssertEqual(scheduler.scheduledDelays, [10, 30, 10])
    }

    func testInactiveAppDoesNotReconnectAndKeepsCurrentDelay() {
        let scheduler = RecordingScheduler()
        var isActive = false
        var reconnectCount = 0
        let sut = WebViewReconnectManager(
            isAppActive: { isActive },
            scheduleTimer: scheduler.schedule(delay:action:)
        )

        sut.start {
            reconnectCount += 1
        }
        scheduler.fireLast()

        XCTAssertEqual(reconnectCount, 0)
        XCTAssertEqual(scheduler.scheduledDelays, [10, 10])

        isActive = true
        scheduler.fireLast()

        XCTAssertEqual(reconnectCount, 1)
        XCTAssertEqual(scheduler.scheduledDelays, [10, 10, 30])
    }
}

@MainActor
private final class RecordingScheduler {
    struct ScheduledTimer {
        let delay: TimeInterval
        let action: @MainActor () -> Void
    }

    private(set) var timers = [ScheduledTimer]()

    var scheduledDelays: [TimeInterval] {
        timers.map(\.delay)
    }

    func schedule(delay: TimeInterval, action: @escaping @MainActor () -> Void) -> () -> Void {
        timers.append(ScheduledTimer(delay: delay, action: action))
        return {}
    }

    func fireLast() {
        timers.last?.action()
    }
}
