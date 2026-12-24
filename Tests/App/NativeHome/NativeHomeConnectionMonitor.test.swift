import Foundation
import HAKit
@testable import HomeAssistant
import Testing
import UIKit

/// A connection that drops says nothing at first, then that the server is being reached, and
/// only after a while that it is lost. Time in the background does not count.
@MainActor
struct NativeHomeConnectionMonitorTests {
    private typealias Phase = NativeHomeConnectionMonitor.Phase

    private let notificationCenter = NotificationCenter()

    private func makeMonitor(
        waitingDelay: Duration = .milliseconds(40),
        lostDelay: Duration = .milliseconds(80)
    ) -> NativeHomeConnectionMonitor {
        NativeHomeConnectionMonitor(
            waitingDelay: waitingDelay,
            lostDelay: lostDelay,
            notificationCenter: notificationCenter
        )
    }

    /// Polls `condition` while the main actor keeps turning, up to `timeout` seconds.
    private func waitUntil(timeout: TimeInterval = 10, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                return false
            }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return true
    }

    @Test func aServerNotReachedSinceLaunchIsBeingReachedThenLost() async {
        let monitor = makeMonitor()
        #expect(monitor.phase == .waiting)

        monitor.begin()
        #expect(monitor.phase == .waiting)
        let lost = await waitUntil { monitor.phase == .lost }
        #expect(lost)
    }

    @Test func aConnectionThatOpensIsReady() async {
        let monitor = makeMonitor(lostDelay: .seconds(60))
        monitor.begin()

        monitor.update(isReady: true)
        #expect(monitor.phase == .ready)
    }

    @Test func aDropThatComesRightBackSaysNothing() async throws {
        let monitor = makeMonitor(waitingDelay: .milliseconds(200), lostDelay: .milliseconds(200))
        monitor.begin()
        monitor.update(isReady: true)
        var phases: [Phase] = []
        let observation = monitor.$phase.dropFirst().sink { phases.append($0) }
        var opened = 0
        let openings = monitor.opened.sink { opened += 1 }

        monitor.update(isReady: false)
        #expect(monitor.phase == .ready)
        #expect(opened == 0)
        monitor.update(isReady: true)
        try await Task.sleep(for: .milliseconds(600))

        #expect(phases.allSatisfy { $0 == .ready })
        // The pages are told of it all the same: they may have missed something.
        #expect(opened == 1)
        withExtendedLifetime([observation, openings]) {}
    }

    @Test func aDropThatLastsIsBeingReachedThenLostAndReadyAgainOnceBack() async {
        let monitor = makeMonitor(waitingDelay: .milliseconds(40), lostDelay: .milliseconds(300))
        monitor.begin()
        monitor.update(isReady: true)

        monitor.update(isReady: false)
        let waiting = await waitUntil { monitor.phase == .waiting }
        #expect(waiting)
        let lost = await waitUntil { monitor.phase == .lost }
        #expect(lost)

        monitor.update(isReady: true)
        #expect(monitor.phase == .ready)
    }

    @Test func timeInTheBackgroundDoesNotCount() async throws {
        let monitor = makeMonitor()
        monitor.begin()
        monitor.update(isReady: true)

        // The app closes its connection when it leaves the front.
        notificationCenter.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        monitor.update(isReady: false)
        try await Task.sleep(for: .milliseconds(400))
        #expect(monitor.phase == .ready)

        // Back in front, the time away counts from there.
        notificationCenter.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        let lost = await waitUntil { monitor.phase == .lost }
        #expect(lost)
    }

    @Test func aConnectionOpenWhenTheAppIsBackInFrontStaysReady() async throws {
        let monitor = makeMonitor()
        monitor.begin()
        monitor.update(isReady: true)

        monitor.didEnterBackground()
        monitor.willEnterForeground()
        try await Task.sleep(for: .milliseconds(300))
        #expect(monitor.phase == .ready)
    }

    @Test func aConnectionIsFollowedThroughItsStates() async {
        let monitor = makeMonitor(lostDelay: .seconds(60))
        let connection = NativeHomeStubConnection { _ in .failure(.internal(debugDescription: "unused")) }
        connection.state = .connecting
        monitor.begin()

        monitor.follow(connection)
        #expect(monitor.phase == .waiting)

        connection.state = .ready(version: "1.0-stub")
        notificationCenter.post(name: HAConnectionState.didTransitionToStateNotification, object: connection)
        let ready = await waitUntil { monitor.phase == .ready }
        #expect(ready)

        connection.state = .disconnected(reason: .disconnected)
        notificationCenter.post(name: HAConnectionState.didTransitionToStateNotification, object: connection)
        let waiting = await waitUntil { monitor.phase == .waiting }
        #expect(waiting)
    }

    @Test func aConnectionAlreadyOpenIsReadyAtOnce() {
        let monitor = makeMonitor(lostDelay: .seconds(60))
        let connection = NativeHomeStubConnection { _ in .failure(.internal(debugDescription: "unused")) }
        monitor.begin()

        monitor.follow(connection)
        #expect(monitor.phase == .ready)
    }

    @Test func stoppedItSaysNothingMore() async throws {
        let monitor = makeMonitor()
        let connection = NativeHomeStubConnection { _ in .failure(.internal(debugDescription: "unused")) }
        monitor.begin()
        monitor.follow(connection)

        monitor.stop()
        connection.state = .disconnected(reason: .disconnected)
        notificationCenter.post(name: HAConnectionState.didTransitionToStateNotification, object: connection)
        try await Task.sleep(for: .milliseconds(300))
        #expect(monitor.phase == .ready)

        // Followed again, it counts from the start.
        monitor.begin()
        #expect(monitor.phase == .waiting)
    }
}
