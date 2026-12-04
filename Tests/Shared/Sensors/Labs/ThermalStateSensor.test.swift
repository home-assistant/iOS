import Foundation
import PromiseKit
@testable import Shared
import XCTest

class ThermalStateSensorTests: LabsSensorTestCase {
    func testReportsTheThermalStateIOSGives() throws {
        for (state, expected, icon) in [
            (ProcessInfo.ThermalState.nominal, "nominal", "mdi:thermometer"),
            (.fair, "fair", "mdi:thermometer"),
            (.serious, "serious", "mdi:thermometer-alert"),
            (.critical, "critical", "mdi:thermometer-alert"),
        ] {
            Current.systemStatus.thermalState = { state }

            let sensors = try hang(ThermalStateSensor(request: request).sensors())

            XCTAssertEqual(sensors.count, 1)
            XCTAssertEqual(sensors[0].UniqueID, "thermal_state")
            XCTAssertEqual(sensors[0].Name, "Thermal State")
            XCTAssertEqual(sensors[0].State as? String, expected)
            XCTAssertEqual(sensors[0].Icon, icon)
        }
    }

    func testIsADiagnostic() {
        XCTAssertEqual(SensorEntityCategory.category(forSensorUniqueID: "thermal_state"), .diagnostic)
    }
}
