import Foundation
import HADashboardKit

/// Generates the lights view: every light of the home, area by area, each area with a button that
/// turns all of its lights on or off. A port of the frontend's `light-view-strategy`.
enum LightViewStrategy {
    static let type = "light"

    static func generate(
        config: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> HADashboardValue {
        let lights = HomeSummary.light.filters.find(in: hass, excluding: config["hidden"]?.stringArrayValue ?? [])
        func tile(_ entityId: String) -> HADashboardValue {
            HADashboardStrategyCards.areaTile(for: entityId, in: hass, includesFeature: false)
        }

        var sections = AreaGroupedSections.sections(hass: hass, strings: strings) { area in
            let areaLights = AreaGroupedSections.entities(lights, inArea: area.areaId, hass: hass)
            guard !areaLights.isEmpty else {
                return []
            }
            let anyOn: HADashboardValue = [
                "condition": "or",
                "conditions": .array(areaLights.map { ["condition": "state", "entity": .string($0), "state": "on"] }),
            ]
            let target: HADashboardValue = ["entity_id": HADashboardValue(areaLights)]
            let heading = AreaGroupedSections.heading(for: area, hass: hass).merging([
                "badges": [
                    // On a phone: a button that turns every light of the area on, or off.
                    [
                        "type": "button",
                        "icon": "mdi:power",
                        "text": .string(strings.lightsOff),
                        "label": .string(strings.turnOnLightsInArea
                            .replacingOccurrences(of: "{area}", with: area.name)),
                        "tap_action": [
                            "action": "perform-action",
                            "perform_action": "light.turn_on",
                            "target": target,
                        ],
                        "visibility": [
                            HADashboardStrategyCards.smallScreenCondition,
                            ["condition": "not", "conditions": [anyOn]],
                        ],
                    ],
                    [
                        "type": "button",
                        "icon": "mdi:power",
                        "color": "orange",
                        "text": .string(strings.lightsOn),
                        "label": .string(strings.turnOffLightsInArea
                            .replacingOccurrences(of: "{area}", with: area.name)),
                        "tap_action": [
                            "action": "perform-action",
                            "perform_action": "light.turn_off",
                            "target": target,
                        ],
                        "visibility": [HADashboardStrategyCards.smallScreenCondition, anyOn],
                    ],
                ],
            ])
            // On a wide screen: one switch for the area, in the first column of its tiles.
            let toggleGroup: HADashboardValue = [
                "type": "toggle-group",
                "color": "amber",
                "entities": HADashboardValue(areaLights),
                "visibility": [HADashboardStrategyCards.largeScreenCondition],
                "grid_options": ["columns": 6, "rows": 1],
            ]
            // A blank before every third tile keeps the tiles clear of the switch's column there.
            let blank: HADashboardValue = [
                "type": "vertical-stack",
                "cards": [],
                "visibility": [HADashboardStrategyCards.largeScreenCondition],
                "grid_options": ["columns": 6, "rows": 1],
            ]
            let tiles = areaLights.enumerated().flatMap { index, entityId in
                index.isMultiple(of: 3) && index != 0 ? [blank, tile(entityId)] : [tile(entityId)]
            }
            return [heading, toggleGroup] + tiles
        }

        let unassigned = AreaGroupedSections.entities(lights, inArea: nil, hass: hass).map(tile)
        if let section = AreaGroupedSections.unassignedSection(
            cards: unassigned,
            heading: strings.otherLights,
            headingWhenAlone: strings.lights,
            isAlone: sections.isEmpty
        ) {
            sections.append(section)
        }
        return ["type": "sections", "max_columns": 2, "sections": .array(sections)]
    }
}
