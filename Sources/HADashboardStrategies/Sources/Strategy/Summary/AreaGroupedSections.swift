import Foundation
import HADashboardKit

/// What the light, climate and security views have in common: one section per floor, then one for
/// the areas on no floor, each area a subtitle over its cards.
///
/// The frontend repeats this loop in each of the three strategies. It is written once here, and
/// each strategy says which cards an area gets.
enum AreaGroupedSections {
    /// - Parameters:
    ///   - otherAreasHeading: What the areas on no floor go under when there are floors too.
    ///     "Other areas" unless the view says otherwise.
    ///   - cards: The cards of one area, without its heading. An area with none is left out.
    static func sections(
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings,
        otherAreasHeading: String? = nil,
        cards: (DashboardArea) -> [HADashboardValue]
    ) -> [HADashboardValue] {
        let hierarchy = AreasFloorHierarchy(floors: hass.floors, areas: hass.areas)
        let floorCount = hierarchy.floors.count + (hierarchy.areas.isEmpty ? 0 : 1)
        var sections: [HADashboardValue] = []

        func areaCards(_ areaIds: [String]) -> [HADashboardValue] {
            areaIds.compactMap(hass.area).flatMap { area -> [HADashboardValue] in
                let cards = cards(area)
                return cards.isEmpty ? [] : cards
            }
        }

        for floorStructure in hierarchy.floors {
            guard let floor = hass.floor(floorStructure.id) else {
                continue
            }
            let cards = areaCards(floorStructure.areas)
            if !cards.isEmpty {
                let heading: HADashboardValue = [
                    "type": "heading",
                    "heading": .string(floorCount > 1 ? floor.name : strings.areas),
                    "icon": .string(floor.displayIcon),
                ]
                sections.append(["type": "grid", "column_span": 2, "cards": .array([heading] + cards)])
            }
        }

        if !hierarchy.areas.isEmpty {
            let cards = areaCards(hierarchy.areas)
            if !cards.isEmpty {
                let heading: HADashboardValue = [
                    "type": "heading",
                    "heading": .string(floorCount > 1 ? otherAreasHeading ?? strings.otherAreas : strings.areas),
                ]
                sections.append(["type": "grid", "column_span": 2, "cards": .array([heading] + cards)])
            }
        }
        return sections
    }

    /// An area's subtitle, which opens the area's view of the home dashboard when there is one.
    static func heading(for area: DashboardArea, hass: HomeAssistantSnapshot) -> HADashboardValue {
        [
            "type": "heading",
            "heading_style": "subtitle",
            "heading": .string(area.name),
            "tap_action": hass.panels.contains("home")
                ? [
                    "action": "navigate",
                    "navigation_path": .string("/home/\(HomeAreaViewStrategy.path(forArea: area.areaId))"),
                ]
                : .null,
        ]
    }

    /// The entities among `entities` that are in an area, or in none for `nil`.
    static func entities(_ entities: [String], inArea areaId: String?, hass: HomeAssistantSnapshot) -> [String] {
        let filter = EntityFilter(area: [areaId])
        return entities.filter { filter.matches($0, in: hass) }
    }

    /// The section of what is in no area, under a heading that depends on whether it is alone.
    static func unassignedSection(
        cards: [HADashboardValue],
        heading: String,
        headingWhenAlone: String,
        isAlone: Bool
    ) -> HADashboardValue? {
        guard !cards.isEmpty else {
            return nil
        }
        let heading: HADashboardValue = ["type": "heading", "heading": .string(isAlone ? headingWhenAlone : heading)]
        return ["type": "grid", "column_span": 2, "cards": .array([heading] + cards)]
    }
}
