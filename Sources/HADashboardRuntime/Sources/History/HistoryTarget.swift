import Foundation
import HADashboardStrategies
import HAKit

/// What the history and logbook pages are asked about: the entities, devices, areas, floors and
/// labels picked, as the frontend's target picker holds them.
public struct HistoryTarget: Equatable, Codable, Sendable {
    public var entityIds: [String]
    public var deviceIds: [String]
    public var areaIds: [String]
    public var floorIds: [String]
    public var labelIds: [String]

    public init(
        entityIds: [String] = [],
        deviceIds: [String] = [],
        areaIds: [String] = [],
        floorIds: [String] = [],
        labelIds: [String] = []
    ) {
        self.entityIds = entityIds
        self.deviceIds = deviceIds
        self.areaIds = areaIds
        self.floorIds = floorIds
        self.labelIds = labelIds
    }

    /// One thing picked.
    public enum Item: Hashable, Sendable {
        case entity(String)
        case device(String)
        case area(String)
        case floor(String)
        case label(String)
    }

    /// Everything picked: entities, then devices, areas, floors and labels.
    public var items: [Item] {
        entityIds.map(Item.entity) + deviceIds.map(Item.device) + areaIds.map(Item.area)
            + floorIds.map(Item.floor) + labelIds.map(Item.label)
    }

    /// Picks something, once.
    public mutating func add(_ item: Item) {
        func append(_ id: String, to ids: inout [String]) {
            if !ids.contains(id) {
                ids.append(id)
            }
        }
        switch item {
        case let .entity(id): append(id, to: &entityIds)
        case let .device(id): append(id, to: &deviceIds)
        case let .area(id): append(id, to: &areaIds)
        case let .floor(id): append(id, to: &floorIds)
        case let .label(id): append(id, to: &labelIds)
        }
    }

    public mutating func remove(_ item: Item) {
        switch item {
        case let .entity(id): entityIds.removeAll { $0 == id }
        case let .device(id): deviceIds.removeAll { $0 == id }
        case let .area(id): areaIds.removeAll { $0 == id }
        case let .floor(id): floorIds.removeAll { $0 == id }
        case let .label(id): labelIds.removeAll { $0 == id }
        }
    }

    /// The entities the activity page lists of a target: the frontend's
    /// `filterLogbookCompatibleEntities` leaves out what changes all the time (counters,
    /// proximity, sensors that read a number) unless it was picked by name.
    public func logbookEntityIds(in hass: HomeAssistantSnapshot, entity: (String) -> HAEntity?) -> [String] {
        let picked = Set(entityIds)
        return resolvedEntityIds(in: hass) { entity($0) != nil }.filter { entityId in
            guard !picked.contains(entityId), let found = entity(entityId) else {
                return true
            }
            let domain = DashboardEntityState.domain(of: entityId)
            if domain == "counter" || domain == "proximity" {
                return false
            }
            return !(domain == "sensor" && EntityHistoryRules.isNumeric(found))
        }
    }

    /// How many things are picked.
    public var count: Int {
        entityIds.count + deviceIds.count + areaIds.count + floorIds.count + labelIds.count
    }

    public var isEmpty: Bool {
        count == 0
    }

    /// The entities the target stands for, as the frontend's `resolveEntityIDs` and the panels
    /// resolve them: what was picked outright first, then what is in each label, floor, area and
    /// device, leaving out what is hidden unless it was picked by name.
    ///
    /// - Parameter hasState: whether the server has a state for an entity; one without is in no
    ///   area or device for this.
    public func resolvedEntityIds(in hass: HomeAssistantSnapshot, hasState: (String) -> Bool) -> [String] {
        var entities = entityIds
        var devices = deviceIds
        var areas = areaIds
        var seenEntities = Set(entities)
        func addEntity(_ entityId: String) {
            if seenEntities.insert(entityId).inserted {
                entities.append(entityId)
            }
        }
        // Labels: every entity that carries one.
        if !labelIds.isEmpty {
            for entry in hass.entities.values.sorted(by: { $0.entityId < $1.entityId })
                where hasState(entry.entityId) && !Set(entry.labels).isDisjoint(with: labelIds) {
                addEntity(entry.entityId)
            }
        }
        // Floors: their areas.
        for area in hass.areas where area.floorId.map(floorIds.contains) == true && !areas.contains(area.areaId) {
            areas.append(area.areaId)
        }
        // Areas: their devices, and the entities placed in them.
        var devicesFromAreas: Set<String> = []
        for areaId in areas {
            for device in hass.devices.values.sorted(by: { $0.id < $1.id }) {
                let parentArea = device.parentDeviceId.flatMap { hass.devices[$0]?.areaId }
                if (device.areaId ?? parentArea) == areaId, !devices.contains(device.id) {
                    devices.append(device.id)
                    devicesFromAreas.insert(device.id)
                }
            }
            for entry in hass.entities.values.sorted(by: { $0.entityId < $1.entityId })
                where entry.areaId == areaId && hasState(entry.entityId) {
                addEntity(entry.entityId)
            }
        }
        // Devices picked outright bring their child devices.
        for device in hass.devices.values.sorted(by: { $0.id < $1.id })
            where device.parentDeviceId.map(deviceIds.contains) == true && !devices.contains(device.id) {
            devices.append(device.id)
        }
        // Devices: their entities, but one with an area of its own when the device came by area.
        for deviceId in devices {
            for entry in hass.entities.values.sorted(by: { $0.entityId < $1.entityId })
                where entry.deviceId == deviceId && hasState(entry.entityId) {
                if devicesFromAreas.contains(deviceId), entry.areaId != nil {
                    continue
                }
                addEntity(entry.entityId)
            }
        }
        let picked = Set(entityIds)
        return entities.filter { picked.contains($0) || hass.entities[$0]?.isHidden != true }
    }
}
