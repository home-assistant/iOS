import Foundation
import HADashboardKit

/// Generates the climate view: thermostats, fans, humidifiers, blinds and window sensors area by
/// area, led by each area's temperature and humidity with their trend. A port of the frontend's
/// `climate-view-strategy`.
enum ClimateViewStrategy {
    static let type = "climate"

    static func generate(
        config: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> HADashboardValue {
        let hidden = Set(config["hidden"]?.stringArrayValue ?? [])
        let entities = HomeSummary.climate.filters.find(in: hass, excluding: Array(hidden))
        // The sensors each area names as its temperature and its humidity.
        var areaSensors: [String: String] = [:]
        for area in hass.areas {
            for (entityId, name) in [
                (area.temperatureEntityId, strings.temperature),
                (area.humidityEntityId, strings.humidity),
            ] {
                if let entityId, !entityId.isEmpty, hass.states[entityId] != nil, !hidden.contains(entityId) {
                    areaSensors[entityId] = name
                }
            }
        }
        func card(_ entityId: String) -> HADashboardValue {
            let tile = HADashboardStrategyCards.areaTile(for: entityId, in: hass)
            guard let name = areaSensors[entityId] else {
                return tile
            }
            return tile.merging(["name": .string(name), "features": [["type": "trend-graph"]]])
        }

        var sections = AreaGroupedSections.sections(hass: hass, strings: strings) { area in
            let sensors = [area.temperatureEntityId, area.humidityEntityId]
                .compactMap { $0 }
                .filter { areaSensors[$0] != nil }
            let others = AreaGroupedSections.entities(entities, inArea: area.areaId, hass: hass)
                .filter { !sensors.contains($0) }
            let cards = (sensors + others).map(card)
            return cards.isEmpty ? [] : [AreaGroupedSections.heading(for: area, hass: hass)] + cards
        }

        let unassigned = AreaGroupedSections.entities(entities, inArea: nil, hass: hass).map(card)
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
}
