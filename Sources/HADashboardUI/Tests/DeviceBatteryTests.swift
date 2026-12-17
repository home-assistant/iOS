@testable import HADashboardUI
import HAKit
import Testing

/// The battery a vacuum's or a mower's details show, against the frontend's `findBatteryEntity`
/// and `findBatteryChargingEntity`.
@MainActor
struct DeviceBatteryTests {
    private static let registry: [String: DashboardEntityRegistryEntry] = Dictionary(
        uniqueKeysWithValues: [
            DashboardEntityRegistryEntry(entityId: "vacuum.robot", deviceId: "robot"),
            DashboardEntityRegistryEntry(entityId: "sensor.robot_battery", deviceId: "robot"),
            DashboardEntityRegistryEntry(entityId: "binary_sensor.robot_battery_low", deviceId: "robot"),
            DashboardEntityRegistryEntry(entityId: "binary_sensor.robot_charging", deviceId: "robot"),
            DashboardEntityRegistryEntry(entityId: "sensor.other_battery", deviceId: "other"),
            DashboardEntityRegistryEntry(entityId: "vacuum.loose"),
        ].map { ($0.entityId, $0) }
    )

    private func battery(_ states: [String: (state: String, deviceClass: String)]) -> DeviceBattery? {
        DeviceBattery.ofDevice(ofEntity: "vacuum.robot", registry: Self.registry) { entityId in
            states[entityId].flatMap {
                DashboardPreviewFixtures.entity(entityId, $0.state, ["device_class": $0.deviceClass])
            }
        }
    }

    @Test func theDevicesBatterySensorIsRead() {
        #expect(battery([
            "sensor.robot_battery": ("71.6", "battery"),
            "sensor.other_battery": ("12", "battery"),
        ]) == DeviceBattery(level: 72, isLow: false, isCharging: false))
    }

    @Test func aSensorComesBeforeABinarySensor() {
        #expect(battery([
            "binary_sensor.robot_battery_low": ("on", "battery"),
            "sensor.robot_battery": ("40", "battery"),
        ])?.level == 40)
    }

    @Test func aBinarySensorOnlySaysLowOrNot() {
        #expect(
            battery(["binary_sensor.robot_battery_low": ("on", "battery")])
                == DeviceBattery(level: nil, isLow: true, isCharging: false)
        )
        #expect(
            battery(["binary_sensor.robot_battery_low": ("off", "battery")])
                == DeviceBattery(level: nil, isLow: false, isCharging: false)
        )
    }

    @Test func chargingComesFromTheDevicesChargingSensor() {
        #expect(battery([
            "sensor.robot_battery": ("40", "battery"),
            "binary_sensor.robot_charging": ("on", "battery_charging"),
        ])?.isCharging == true)
    }

    @Test func aBatteryWithoutANumberIsLeftOut() {
        #expect(battery(["sensor.robot_battery": ("unavailable", "battery")]) == nil)
    }

    @Test func noDeviceNoBattery() {
        let found = DeviceBattery.ofDevice(ofEntity: "vacuum.loose", registry: Self.registry) { _ in nil }
        #expect(found == nil)
        #expect(battery([:]) == nil)
    }
}
