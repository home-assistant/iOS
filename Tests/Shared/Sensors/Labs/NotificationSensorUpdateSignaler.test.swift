import AVFoundation
import EventKit
import Foundation
import MediaPlayer
import PromiseKit
@testable import Shared
import UIKit
import XCTest

class NotificationSensorUpdateSignalerTests: LabsSensorTestCase {
    func testEverySignalerFollowsItsNotificationsOnlyWhileObserving() {
        // No path known yet, so the network signaler has nothing to replay as it starts.
        Current.systemStatus.networkPath = { nil }
        let cases: [(String, (@escaping () -> Void) -> BaseSensorUpdateSignaler, Notification.Name)] = [
            (
                "thermal",
                { ThermalStateSensorUpdateSignaler(signal: $0) },
                ProcessInfo.thermalStateDidChangeNotification
            ),
            ("network", { NetworkStatusSensorUpdateSignaler(signal: $0) }, NetworkPathMonitor.didChangeNotification),
            ("region", { RegionSensorUpdateSignaler(signal: $0) }, .NSSystemTimeZoneDidChange),
            (
                "orientation",
                { ScreenOrientationSensorUpdateSignaler(signal: $0) },
                UIDevice.orientationDidChangeNotification
            ),
            ("audio", { AudioRouteSensorUpdateSignaler(signal: $0) }, AVAudioSession.routeChangeNotification),
            (
                "lock",
                { DeviceLockSensorUpdateSignaler(signal: $0) },
                UIApplication.protectedDataDidBecomeAvailableNotification
            ),
            ("music", { NowPlayingSensorUpdateSignaler(signal: $0) }, .MPMusicPlayerControllerPlaybackStateDidChange),
            ("calendar", { NextCalendarEventSensorUpdateSignaler(signal: $0) }, .EKEventStoreChanged),
        ]

        for (label, make, name) in cases {
            var signals = 0
            let signaler = make { signals += 1 }

            NotificationCenter.default.post(name: name, object: nil)
            signaler.observe()
            signaler.observe()
            NotificationCenter.default.post(name: name, object: nil)
            signaler.stopObserving()
            signaler.stopObserving()
            NotificationCenter.default.post(name: name, object: nil)

            XCTAssertEqual(signals, 1, label)
        }
    }
}
