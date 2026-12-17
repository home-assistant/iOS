import Foundation
import HADashboardKit

/// Generates the maintenance view: every battery and every problem sensor of the home, area by
/// area. A port of the frontend's `maintenance-view-strategy`.
enum MaintenanceViewStrategy {
    static let type = "maintenance"

    static func generate(hass: HomeAssistantSnapshot, strings: HomeDashboardStrings) -> HADashboardValue {
        let entities = HomeSummary.maintenance.filters.find(in: hass)

        var sections = AreaGroupedSections.sections(
            hass: hass,
            strings: strings,
            otherAreasHeading: strings.otherDevices
        ) { area in
            let cards = AreaGroupedSections.entities(entities, inArea: area.areaId, hass: hass)
                .map { tile(for: $0, in: hass) }
            return cards.isEmpty ? [] : [AreaGroupedSections.heading(for: area, hass: hass)] + cards
        }

        let unassigned = AreaGroupedSections.entities(entities, inArea: nil, hass: hass).map { tile(for: $0, in: hass) }
        if let section = AreaGroupedSections.unassignedSection(
            cards: unassigned,
            heading: strings.otherDevices,
            headingWhenAlone: strings.devices,
            isAlone: sections.isEmpty
        ) {
            sections.append(section)
        }
        return ["type": "sections", "max_columns": 2, "sections": .array(sections)]
    }

    /// A battery is named after the device it is in, which is what runs out. A problem is named
    /// after its device and itself, since a device can have several. An entity with no device
    /// keeps its own name. The frontend's `computeMaintenanceTileCard`.
    private static func tile(for entityId: String, in hass: HomeAssistantSnapshot) -> HADashboardValue {
        guard hass.entities[entityId]?.deviceId != nil else {
            return ["type": "tile", "entity": .string(entityId), "name": ["type": "entity"]]
        }
        let isProblem = hass.states[entityId]?.deviceClass == "problem"
        return [
            "type": "tile",
            "entity": .string(entityId),
            "name": isProblem ? [["type": "device"], ["type": "entity"]] : ["type": "device"],
        ]
    }
}
