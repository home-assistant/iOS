import Foundation
import HADashboardKit

/// Generates the view of every media player, grouped by floor and area. A port of the frontend's
/// `home-media-players-view-strategy`.
enum HomeMediaPlayersViewStrategy {
    static let type = "home-media-players"
    static let path = "media-players"

    static func generate(hass: HomeAssistantSnapshot, strings: HomeDashboardStrings) -> HADashboardValue {
        let home = AreasFloorHierarchy(floors: hass.floors, areas: hass.areas)
        let players = HomeSummary.mediaPlayers.filters.find(among: hass.entityIds, in: hass)
        let floorCount = home.floors.count + (home.areas.isEmpty ? 0 : 1)
        var sections: [HADashboardValue] = []

        func card(_ entityId: String) -> HADashboardValue {
            ["type": "media-control", "entity": .string(entityId)]
        }

        /// A subtitle per area that has players, followed by them.
        func areaCards(_ areaIds: [String]) -> [HADashboardValue] {
            var cards: [HADashboardValue] = []
            for areaId in areaIds {
                guard let area = hass.area(areaId) else {
                    continue
                }
                let filter = EntityFilter(area: [areaId])
                let areaPlayers = players.filter { filter.matches($0, in: hass) }
                guard !areaPlayers.isEmpty else {
                    continue
                }
                cards.append([
                    "heading_style": "subtitle",
                    "type": "heading",
                    "heading": .string(area.name),
                    "tap_action": [
                        "action": "navigate",
                        "navigation_path": .string(HomeAreaViewStrategy.path(forArea: areaId)),
                    ],
                ])
                cards.append(contentsOf: areaPlayers.map(card))
            }
            return cards
        }

        for floorStructure in home.floors {
            guard let floor = hass.floor(floorStructure.id) else {
                continue
            }
            let cards = areaCards(floorStructure.areas)
            guard !cards.isEmpty else {
                continue
            }
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(floorCount > 1 ? floor.name : strings.areas),
                "icon": .string(floor.displayIcon),
            ]
            sections.append(["type": "grid", "column_span": 2, "cards": .array([heading] + cards)])
        }

        if !home.areas.isEmpty {
            let cards = areaCards(home.areas)
            if !cards.isEmpty {
                let heading: HADashboardValue = [
                    "type": "heading",
                    "heading": .string(floorCount > 1 ? strings.otherAreas : strings.areas),
                ]
                sections.append(["type": "grid", "column_span": 2, "cards": .array([heading] + cards)])
            }
        }

        let unassignedFilter = EntityFilter(area: [nil])
        let unassigned = players.filter { unassignedFilter.matches($0, in: hass) }
        if !unassigned.isEmpty {
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(sections.isEmpty ? strings.mediaPlayers : strings.otherMediaPlayers),
            ]
            sections.append(["type": "grid", "column_span": 2, "cards": .array([heading] + unassigned.map(card))])
        }

        return ["type": "sections", "max_columns": 2, "sections": .array(sections)]
    }
}
