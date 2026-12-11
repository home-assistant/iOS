import Foundation
import PromiseKit
@testable import Shared
import XCTest

class AppleWatchSensorTests: LabsSensorTestCase {
    func testReportsWhetherAWatchIsPairedInstalledAndReachable() throws {
        Current.systemStatus.isWatchReachable = { true }

        for (state, isPaired, isInstalled, isReachable) in [
            (HAWatchConnectivity.WatchState.notPaired, false, false, false),
            (.paired(.notInstalled), true, false, false),
            (.paired(.installed(.notEnabled, nil)), true, true, true),
        ] {
            Current.systemStatus.watchState = { state }

            let watch = try hang(AppleWatchSensor(request: request).sensors())[0]

            XCTAssertEqual(watch.UniqueID, "apple_watch")
            XCTAssertEqual(watch.Name, "Apple Watch")
            XCTAssertEqual(watch.Type, "binary_sensor")
            XCTAssertEqual(watch.State as? Bool, isPaired)
            XCTAssertEqual(watch.Icon, isPaired ? "mdi:watch" : "mdi:watch-off")
            XCTAssertEqual(watch.Attributes?["Watch App Installed"] as? Bool, isInstalled)
            XCTAssertEqual(watch.Attributes?["Reachable"] as? Bool, isReachable)
        }
    }

    func testAnInstalledAppThatCannotBeReachedSaysSo() throws {
        Current.systemStatus.watchState = { .paired(.installed(.notEnabled, nil)) }
        Current.systemStatus.isWatchReachable = { false }

        let watch = try hang(AppleWatchSensor(request: request).sensors())[0]

        XCTAssertEqual(watch.Attributes?["Reachable"] as? Bool, false)
    }

    func testTheSignalerFollowsTheWatch() {
        var signals = 0
        let signaler = AppleWatchSensorUpdateSignaler(signal: { signals += 1 })
        let observing = expectation(description: "observing")
        signaler.notifyObservation = { observing.fulfill() }

        signaler.observe()
        wait(for: [observing], timeout: 1)
        XCTAssertTrue(signaler.isObserving)

        signaler.stopObserving()
        XCTAssertFalse(signaler.isObserving)
        XCTAssertEqual(signals, 0)
    }

    func testTheRealWatchCanBeAskedAbout() {
        let status = SystemStatusWrapper()
        _ = status.watchState()
        _ = status.isWatchReachable()
    }
}
