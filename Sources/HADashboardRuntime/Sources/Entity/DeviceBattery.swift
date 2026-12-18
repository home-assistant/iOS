import Foundation
import HAKit
import HAVocabulary

/// The battery of the device an entity belongs to, as the details of a vacuum or a mower show
/// it: the frontend's `findBatteryEntity` and `findBatteryChargingEntity`.
public struct DeviceBattery: Equatable {
    /// 0 to 100, or `nil` when a binary sensor is all the device has to say about its battery.
    public let level: Double?
    /// What that binary sensor says. A level speaks for itself.
    public let isLow: Bool
    public let isCharging: Bool

    public init(level: Double?, isLow: Bool, isCharging: Bool) {
        self.level = level
        self.isLow = isLow
        self.isCharging = isCharging
    }

    /// - Parameters:
    ///   - entityId: The entity whose device is looked at.
    ///   - registry: The entity registry, by entity id.
    ///   - state: The state of an entity, when the server has one.
    /// - Returns: `nil` when the entity has no device, its device has no battery entity, or that
    ///   entity's state is neither a number nor a binary sensor's.
    public static func ofDevice(
        ofEntity entityId: String,
        registry: [String: DashboardEntityRegistryEntry],
        state: (String) -> HAEntity?
    ) -> DeviceBattery? {
        guard let deviceId = registry[entityId]?.deviceId else { return nil }
        let siblings = registry.values
            .filter { $0.deviceId == deviceId }
            .map(\.entityId)
            .sorted()
            .compactMap(state)
        let deviceClass: (HAEntity) -> DeviceClass? = { entity in
            (entity.attributes["device_class"] as? String).flatMap(DeviceClass.init(rawValue:))
        }
        // A sensor before a binary sensor: `batteryPriorities`.
        let battery = [Domain.sensor, Domain.binarySensor].lazy.compactMap { domain in
            siblings.first { Domain(entityId: $0.entityId) == domain && deviceClass($0) == .battery }
        }.first
        guard let battery else { return nil }
        let isCharging = siblings.first { deviceClass($0) == .batteryCharging }?.state == "on"
        if Domain(entityId: battery.entityId) == .binarySensor {
            return DeviceBattery(level: nil, isLow: battery.state == "on", isCharging: isCharging)
        }
        guard let level = Double(battery.state) else { return nil }
        return DeviceBattery(level: level.rounded(), isLow: false, isCharging: isCharging)
    }
}
