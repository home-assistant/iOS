import AVFoundation
import EventKit
import Foundation
import MediaPlayer
import PromiseKit
@testable import Shared
import UIKit
import XCTest

class NotificationSensorUpdateSignalerTests: LabsSensorTestCase {
    func testOwnedSourcesOnlySignalForTheAppsOwnInstance() {
        let center = NotificationCenter()
        var signals = 0
        let network = NetworkStatusSensorUpdateSignaler(signal: { signals += 1 })
        let audio = AudioRouteSensorUpdateSignaler(signal: { signals += 1 })
        for signaler in [network, audio] as [NotificationSensorUpdateSignaler] {
            signaler.notificationCenter = center
            signaler.observe()
        }

        center.post(name: NetworkPathMonitor.didChangeNotification, object: NetworkPathMonitor())
        center.post(name: SystemStatusWrapper.carPlaySceneDidChangeNotification, object: SystemStatusWrapper())
        XCTAssertEqual(signals, 0)

        center.post(name: NetworkPathMonitor.didChangeNotification, object: Current.systemStatus.networkPathMonitor)
        center.post(name: SystemStatusWrapper.carPlaySceneDidChangeNotification, object: Current.systemStatus)
        XCTAssertEqual(signals, 2)
    }

    func testEverySignalerFollowsItsNotificationsOnlyWhileObserving() {
        // No path known yet, so the network signaler has nothing to replay as it starts.
        Current.systemStatus.networkPath = { nil }
        let cases: [(String, (@escaping () -> Void) -> NotificationSensorUpdateSignaler, Notification.Name)] = [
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

        // A center of its own, so the system notifications posted here reach no other signaler.
        let center = NotificationCenter()
        let status = Current.systemStatus
        for (label, make, name) in cases {
            var signals = 0
            let signaler = make { signals += 1 }
            signaler.notificationCenter = center
            let sender: AnyObject? = name == NetworkPathMonitor.didChangeNotification
                ? status.networkPathMonitor
                : nil

            center.post(name: name, object: sender)
            signaler.observe()
            signaler.observe()
            center.post(name: name, object: sender)
            signaler.stopObserving()
            signaler.stopObserving()
            center.post(name: name, object: sender)

            XCTAssertEqual(signals, 1, label)
        }
    }
}
