import Foundation
import HADashboardKit

/// Everything about a server a strategy generates a dashboard from: the frontend's `hass` object,
/// reduced to what the strategies read.
///
/// A value, so generating a dashboard is a pure function of it and can run off the main thread.
public struct HomeAssistantSnapshot: Equatable, Sendable {
    public var states: [String: DashboardEntityState]
    public var entities: [String: DashboardEntityRegistryEntry]
    public var devices: [String: DashboardDevice]
    /// In the order the user arranged them, which is the order the dashboard shows them in.
    public var areas: [DashboardArea]
    /// In the order the user arranged them.
    public var floors: [DashboardFloor]
    /// The URL paths of the server's panels: `light`, `climate`, `energy`…
    public var panels: Set<String>
    /// The loaded integrations, from the server's configuration.
    public var components: Set<String>
    public var user: DashboardUser?
    /// False while Home Assistant is still starting.
    public var isRunning: Bool
    public var isRecoveryMode: Bool
    /// `nil` when the energy integration is not set up.
    public var energyPreferences: DashboardEnergyPreferences?
    /// The entities the usage prediction integration expects the user to want now, most likely
    /// first. `nil` when it has not been asked or is not loaded.
    public var predictedCommonControls: [String]?

    public init(
        states: [DashboardEntityState] = [],
        entities: [DashboardEntityRegistryEntry] = [],
        devices: [DashboardDevice] = [],
        areas: [DashboardArea] = [],
        floors: [DashboardFloor] = [],
        panels: Set<String> = [],
        components: Set<String> = [],
        user: DashboardUser? = nil,
        isRunning: Bool = true,
        isRecoveryMode: Bool = false,
        energyPreferences: DashboardEnergyPreferences? = nil,
        predictedCommonControls: [String]? = nil
    ) {
        self.states = Dictionary(states.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        self.entities = Dictionary(entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        self.devices = Dictionary(devices.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        self.areas = areas
        self.floors = floors
        self.panels = panels
        self.components = components
        self.user = user
        self.isRunning = isRunning
        self.isRecoveryMode = isRecoveryMode
        self.energyPreferences = energyPreferences
        self.predictedCommonControls = predictedCommonControls
    }

    /// Every entity id, sorted. The frontend walks its states in the order the server sent them,
    /// which nothing here could reproduce; sorted is at least the same every time.
    public var entityIds: [String] {
        states.keys.sorted()
    }

    public func area(_ areaId: String?) -> DashboardArea? {
        guard let areaId else {
            return nil
        }
        return areas.first { $0.areaId == areaId }
    }

    public func floor(_ floorId: String?) -> DashboardFloor? {
        guard let floorId else {
            return nil
        }
        return floors.first { $0.floorId == floorId }
    }

    /// The area a device is in: its own, else its parent device's. The frontend's
    /// `getDeviceAreaId`.
    public func areaId(of device: DashboardDevice) -> String? {
        if let areaId = device.areaId {
            return areaId
        }
        return device.parentDeviceId.flatMap { devices[$0]?.areaId }
    }

    /// Where an entity sits in the home. An entity the registry does not know has no context at
    /// all, as in the frontend's `getEntityContext`.
    public func context(of entityId: String) -> DashboardEntityContext {
        guard let entry = entities[entityId] else {
            return DashboardEntityContext(entry: nil, device: nil, area: nil, floor: nil)
        }
        let device = entry.deviceId.flatMap { devices[$0] }
        let area = area(entry.areaId ?? device.flatMap(areaId(of:)))
        return DashboardEntityContext(entry: entry, device: device, area: area, floor: floor(area?.floorId))
    }
}
