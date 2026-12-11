import Foundation
import PromiseKit
@testable import Shared
import UIKit
import XCTest

class InterfaceSensorsTests: LabsSensorTestCase {
    func testAppearanceReportsLightAndDark() throws {
        Current.systemStatus.userInterfaceStyle = { .dark }
        let dark = try hang(AppearanceSensor(request: request).sensors())[0]
        XCTAssertEqual(dark.UniqueID, "appearance")
        XCTAssertEqual(dark.Name, "Appearance")
        XCTAssertEqual(dark.State as? String, "dark")
        XCTAssertEqual(dark.Icon, "mdi:weather-night")

        Current.systemStatus.userInterfaceStyle = { .light }
        let light = try hang(AppearanceSensor(request: request).sensors())[0]
        XCTAssertEqual(light.State as? String, "light")
        XCTAssertEqual(light.Icon, "mdi:white-balance-sunny")

        Current.systemStatus.userInterfaceStyle = { nil }
        XCTAssertEqual(try hang(AppearanceSensor(request: request).sensors())[0].State as? String, "unavailable")

        XCTAssertEqual(AppearanceSensor.description(of: .unspecified), "unspecified")
    }

    func testScreenOrientationReportsTheSceneOrientation() throws {
        Current.systemStatus.interfaceOrientation = { .landscapeLeft }
        let landscape = try hang(ScreenOrientationSensor(request: request).sensors())[0]
        XCTAssertEqual(landscape.UniqueID, "screen_orientation")
        XCTAssertEqual(landscape.Name, "Screen Orientation")
        XCTAssertEqual(landscape.State as? String, "landscape_left")
        XCTAssertEqual(landscape.Icon, "mdi:phone-rotate-landscape")

        Current.systemStatus.interfaceOrientation = { nil }
        let unknown = try hang(ScreenOrientationSensor(request: request).sensors())[0]
        XCTAssertEqual(unknown.State as? String, "unavailable")
        XCTAssertEqual(unknown.Icon, "mdi:phone-rotate-portrait")

        XCTAssertEqual(ScreenOrientationSensor.description(of: .portrait), "portrait")
        XCTAssertEqual(ScreenOrientationSensor.description(of: .portraitUpsideDown), "portrait_upside_down")
        XCTAssertEqual(ScreenOrientationSensor.description(of: .landscapeRight), "landscape_right")
        XCTAssertEqual(ScreenOrientationSensor.description(of: .unknown), "unknown")
    }

    func testDeviceLockedIsTheOppositeOfProtectedDataBeingAvailable() throws {
        Current.systemStatus.isProtectedDataAvailable = { false }
        let locked = try hang(DeviceLockSensor(request: request).sensors())[0]
        XCTAssertEqual(locked.UniqueID, "device_locked")
        XCTAssertEqual(locked.Name, "Device Locked")
        XCTAssertEqual(locked.Type, "binary_sensor")
        XCTAssertEqual(locked.State as? Bool, true)
        XCTAssertEqual(locked.Icon, "mdi:cellphone-lock")

        Current.systemStatus.isProtectedDataAvailable = { true }
        XCTAssertEqual(try hang(DeviceLockSensor(request: request).sensors())[0].State as? Bool, false)

        Current.systemStatus.isProtectedDataAvailable = { nil }
        XCTAssertEqual(try hang(DeviceLockSensor(request: request).sensors())[0].State as? String, "unavailable")
    }

    func testTheRealInterfaceReadsAnswerWithoutAnApp() {
        let previous = Current.application
        defer { Current.application = previous }
        Current.application = nil

        let status = SystemStatusWrapper()
        XCTAssertNil(status.userInterfaceStyle())
        XCTAssertNil(status.interfaceOrientation())
        XCTAssertNil(status.isProtectedDataAvailable())
    }
}
