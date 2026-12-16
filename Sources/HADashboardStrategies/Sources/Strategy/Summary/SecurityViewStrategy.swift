import Foundation
import HADashboardKit

/// Generates the security view: the user's favorites, then cameras, alarms, locks, doors and
/// safety sensors area by area, beside the alerts that are active and what happened today. A port
/// of the frontend's `security-view-strategy`, without its edit mode.
enum SecurityViewStrategy {
    static let type = "security"

    static func generate(
        config: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> HADashboardValue {
        let filters = HomeSummary.security.filters
        let entities = filters.find(in: hass, excluding: config["hidden"]?.stringArrayValue ?? [])
        func tile(_ entityId: String) -> HADashboardValue {
            HADashboardStrategyCards.areaTile(for: entityId, in: hass, includesFeature: false)
        }

        var sections: [HADashboardValue] = []

        let favorites = (config["favorite_entities"]?.stringArrayValue ?? []).filter { entityId in
            hass.states[entityId] != nil && filters.contains { $0.matches(entityId, in: hass) }
        }
        if !favorites.isEmpty {
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(strings.favorites),
                "heading_style": "title",
            ]
            sections.append([
                "type": "grid",
                "column_span": 2,
                "cards": .array([heading] + favorites.map(HADashboardStrategyCards.favorite)),
            ])
        }

        sections += AreaGroupedSections.sections(hass: hass, strings: strings) { area in
            let cards = AreaGroupedSections.entities(entities, inArea: area.areaId, hass: hass).map(tile)
            return cards.isEmpty ? [] : [AreaGroupedSections.heading(for: area, hass: hass)] + cards
        }

        let unassigned = AreaGroupedSections.entities(entities, inArea: nil, hass: hass).map(tile)
        if let section = AreaGroupedSections.unassignedSection(
            cards: unassigned,
            heading: strings.otherDevices,
            headingWhenAlone: strings.devices,
            isAlone: sections.isEmpty
        ) {
            sections.append(section)
        }

        // Beside the devices: the alerts that are active, over the day's activity.
        var sidebarSections: [HADashboardValue] = []
        let alerts = SecurityAlertEntity.list(from: config["alert_entities"])
            .filter { !SecurityAlertEntity.activeStates(for: $0.entity).isEmpty }
        let alertVisibilities: [HADashboardValue] = alerts.map { alert in
            let states = SecurityAlertEntity.activeStates(for: alert.entity)
            return [
                "condition": "state",
                "entity": .string(alert.entity),
                "state": states.count == 1 ? .string(states[0]) : HADashboardValue(states),
            ]
        }
        let anyAlertActive: HADashboardValue = ["condition": "or", "conditions": .array(alertVisibilities)]
        if !alerts.isEmpty {
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(strings.activeAlerts),
                "heading_style": "title",
            ]
            let cards: [HADashboardValue] = zip(alerts, alertVisibilities).map { alert, visibility in
                [
                    "type": "alert",
                    "entity": .string(alert.entity),
                    "alert_color": alert.resolvedSeverity(in: hass) == .alert ? "red" : "amber",
                    "visibility": [visibility],
                    "grid_options": ["columns": 12],
                ]
            }
            sidebarSections.append([
                "type": "grid",
                "visibility": [anyAlertActive],
                "cards": .array([heading] + cards),
            ])
        }

        let persons = hass.entityIds.filter { DashboardEntityState.domain(of: $0) == "person" }
        let logbookEntities = entities + persons
        let hasLogbook = hass.components.contains("logbook") && !logbookEntities.isEmpty
        if hasLogbook {
            sidebarSections.append([
                "type": "grid",
                "cards": [
                    ["type": "heading", "heading": .string(strings.activity), "heading_style": "title"],
                    [
                        "type": "logbook",
                        "target": ["entity_id": HADashboardValue(logbookEntities)],
                        "hours_to_show": 24,
                        "grid_options": ["columns": 12],
                    ],
                ],
            ])
        }

        var sidebar: HADashboardValue = .null
        if !sidebarSections.isEmpty {
            sidebar = [
                "sections": .array(sidebarSections),
                // With nothing but alerts in it, the sidebar is only there while one is active.
                "visibility": !hasLogbook && !alerts.isEmpty ? [anyAlertActive] : .null,
                "content_label": .string(strings.devices),
                "sidebar_label": .string(strings.activity),
            ]
        }
        return ["type": "sections", "max_columns": 3, "sections": .array(sections), "sidebar": sidebar]
    }
}
