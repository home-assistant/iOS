import AVFoundation
import Foundation
import PromiseKit
@testable import Shared
import XCTest

class AudioRouteSensorTests: LabsSensorTestCase {
    func testCarPlayIsOnWhenACarIsInTheRoute() throws {
        Current.systemStatus.audioOutputs = { [AudioRouteOutput(portType: .carAudio, name: "My Car")] }

        let sensors = try hang(AudioRouteSensor(request: request).sensors())

        let carPlay = try sensor(.carPlay, in: sensors)
        XCTAssertEqual(carPlay.Name, "CarPlay")
        XCTAssertEqual(carPlay.Type, "binary_sensor")
        XCTAssertEqual(carPlay.DeviceClass?.rawValue, "connectivity")
        XCTAssertEqual(carPlay.State as? Bool, true)

        let device = try sensor(.audioOutputDevice, in: sensors)
        XCTAssertEqual(device.Name, "Audio Output Device")
        XCTAssertEqual(device.State as? String, "My Car")
        XCTAssertEqual(device.Icon, "mdi:car")
        XCTAssertEqual(device.Attributes?["Is Bluetooth"] as? Bool, false)
    }

    func testReportsTheNamesOfEveryOutput() throws {
        Current.systemStatus.audioOutputs = {
            [
                AudioRouteOutput(portType: .bluetoothA2DP, name: "AirPods Pro"),
                AudioRouteOutput(portType: .builtInSpeaker, name: "Speaker"),
            ]
        }

        let sensors = try hang(AudioRouteSensor(request: request).sensors())

        XCTAssertEqual(try sensor(.carPlay, in: sensors).State as? Bool, false)
        let device = try sensor(.audioOutputDevice, in: sensors)
        XCTAssertEqual(device.State as? String, "AirPods Pro, Speaker")
        XCTAssertEqual(device.Icon, "mdi:headphones-bluetooth")
        XCTAssertEqual(device.Attributes?["Is Bluetooth"] as? Bool, true)
    }

    func testIconFollowsTheFirstOutput() throws {
        for (port, icon) in [
            (AVAudioSession.Port.headphones, "mdi:headphones"),
            (.airPlay, "mdi:cast-audio"),
            (.builtInReceiver, "mdi:speaker"),
        ] {
            Current.systemStatus.audioOutputs = { [AudioRouteOutput(portType: port, name: "Output")] }
            let device = try sensor(.audioOutputDevice, in: hang(AudioRouteSensor(request: request).sensors()))
            XCTAssertEqual(device.Icon, icon, port.rawValue)
        }

        Current.systemStatus.audioOutputs = { [] }
        let silent = try sensor(.audioOutputDevice, in: hang(AudioRouteSensor(request: request).sensors()))
        XCTAssertEqual(silent.State as? String, "")
        XCTAssertEqual(silent.Icon, "mdi:speaker")
    }

    func testTheCarPlaySceneCountsWhileACallTakesTheAudioAway() throws {
        Current.systemStatus.audioOutputs = { [AudioRouteOutput(portType: .builtInReceiver, name: "Receiver")] }
        let changed = expectation(
            forNotification: SystemStatusWrapper.carPlaySceneDidChangeNotification,
            object: Current.systemStatus
        )

        Current.systemStatus.setCarPlaySceneConnected(true)
        wait(for: [changed], timeout: 1)
        XCTAssertTrue(Current.systemStatus.isCarPlaySceneConnected())
        XCTAssertEqual(
            try sensor(.carPlay, in: hang(AudioRouteSensor(request: request).sensors())).State as? Bool,
            true
        )

        Current.systemStatus.setCarPlaySceneConnected(false)
        XCTAssertEqual(
            try sensor(.carPlay, in: hang(AudioRouteSensor(request: request).sensors())).State as? Bool,
            false
        )
    }

    func testTheRealRouteCanBeRead() {
        _ = SystemStatusWrapper().audioOutputs()
    }
}
