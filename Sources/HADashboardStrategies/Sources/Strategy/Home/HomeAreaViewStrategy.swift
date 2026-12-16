import Foundation
import HADashboardKit

/// Generates the view of one area: its lights, climate, security and media players, then the rest
/// of its devices. A port of the frontend's `home-area-view-strategy`.
enum HomeAreaViewStrategy {
    static let type = "home-area"

    /// The path of an area's view within the home dashboard.
    static func path(forArea areaId: String) -> String {
        "areas-\(areaId)"
    }

    // One function, as in the frontend: split up, it could no longer be read beside the TypeScript.
    // swiftlint:disable:next cyclomatic_complexity
    static func generate(
        config: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> HADashboardValue? {
        guard let areaId = config["area"]?.stringValue, let area = hass.area(areaId) else {
            return nil
        }
        let isHomePanel = config["home_panel"]?.boolValue ?? false
        let isAdmin = hass.user?.isAdmin ?? false
        func tile(_ entityId: String) -> HADashboardValue {
            HADashboardStrategyCards.areaTile(for: entityId, in: hass)
        }
        func navigate(_ path: String) -> HADashboardValue {
            ["action": "navigate", "navigation_path": .string(path)]
        }

        var badges: [HADashboardValue] = []
        if let entityId = area.temperatureEntityId, !entityId.isEmpty {
            badges.append(["entity": .string(entityId), "type": "entity", "color": "red"])
        }
        if let entityId = area.humidityEntityId, !entityId.isEmpty {
            badges.append(["entity": .string(entityId), "type": "entity", "color": "indigo"])
        }

        let areaFilter = EntityFilter(area: [areaId])
        let areaEntities = hass.entityIds.filter { areaFilter.matches($0, in: hass) }

        func entities(of summary: HomeSummary, hiddenKey: String? = nil) -> [String] {
            let hidden = Set(hiddenKey.flatMap { config[$0]?.stringArrayValue } ?? [])
            return summary.filters.find(among: areaEntities, in: hass).filter { !hidden.contains($0) }
        }
        let light = entities(of: .light, hiddenKey: "light_hidden_entities")
        let climate = entities(of: .climate, hiddenKey: "climate_hidden_entities")
        let security = entities(of: .security, hiddenKey: "security_hidden_entities")
        let mediaPlayers = entities(of: .mediaPlayers)
        let persons = entities(of: .persons)

        var sections: [HADashboardValue] = []

        if !light.isEmpty {
            let anyOn: HADashboardValue = [
                "condition": "or",
                "conditions": .array(light.map { ["condition": "state", "entity": .string($0), "state": "on"] }),
            ]
            let target: HADashboardValue = ["entity_id": HADashboardValue(light)]
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(strings.lights),
                "icon": .string(HomeSummary.light.icon),
                "tap_action": hass.panels.contains("light") ? navigate("/light?historyBack=1") : .null,
                "badges": [
                    // While every light is off: a button that turns them all on.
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
                        "visibility": [["condition": "not", "conditions": [anyOn]]],
                    ],
                    // While any is on: a button that turns them all off.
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
                        "visibility": [anyOn],
                    ],
                ],
            ]
            sections.append(["type": "grid", "cards": .array([heading] + light.map(tile))])
        }

        func summarySection(
            _ summary: HomeSummary,
            _ entities: [String],
            tapAction: HADashboardValue
        ) -> HADashboardValue {
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(strings.label(for: summary)),
                "icon": .string(summary.icon),
                "tap_action": tapAction,
            ]
            return ["type": "grid", "cards": .array([heading] + entities.map(tile))]
        }

        if !climate.isEmpty {
            let action = hass.panels.contains("climate") ? navigate("/climate?historyBack=1") : .null
            sections.append(summarySection(.climate, climate, tapAction: action))
        }
        if !security.isEmpty {
            let action = hass.panels.contains("security") ? navigate("/security?historyBack=1") : .null
            sections.append(summarySection(.security, security, tapAction: action))
        }
        if !mediaPlayers.isEmpty {
            let action = navigate("\(HomeMediaPlayersViewStrategy.path)?historyBack=1")
            sections.append(summarySection(.mediaPlayers, mediaPlayers, tapAction: action))
        }

        // Every summary but maintenance claims its entities; what is left is grouped by device.
        let summaryEntities = Set(light + climate + security + mediaPlayers + persons)

        let sceneFilter = EntityFilter(domain: ["scene"], entityCategory: ["none"])
        let scenes = areaEntities.filter { sceneFilter.matches($0, in: hass) }
        if !scenes.isEmpty {
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(strings.scenes),
                "icon": "mdi:palette",
                "tap_action": isAdmin ? navigate("/config/scene/dashboard") : .null,
            ]
            sections.append(["type": "grid", "cards": .array([heading] + scenes.map(tile))])
        }

        let automationFilter = EntityFilter(domain: ["automation"], entityCategory: ["none"])
        let automations = areaEntities.filter { automationFilter.matches($0, in: hass) }

        let otherEntities = areaEntities.filter { entityId in
            !summaryEntities.contains(entityId) && !scenes.contains(entityId) && !automations.contains(entityId)
        }

        // Grouped by device, in the order each device is first met; entities without one go last.
        var deviceOrder: [String] = []
        var entitiesByDevice: [String: [String]] = [:]
        var unassignedEntities: [String] = []
        for entityId in otherEntities {
            guard let device = hass.context(of: entityId).device else {
                unassignedEntities.append(entityId)
                continue
            }
            if entitiesByDevice[device.id] == nil {
                deviceOrder.append(device.id)
            }
            entitiesByDevice[device.id, default: []].append(entityId)
        }
        var groups: [(deviceId: String?, entities: [String])] = deviceOrder.map { ($0, entitiesByDevice[$0] ?? []) }
        if !unassignedEntities.isEmpty {
            groups.append((nil, unassignedEntities))
        }

        let batteryFilter = EntityFilter(domain: ["sensor"], deviceClass: ["battery"])
        var deviceSections: [HADashboardValue] = []
        for group in groups {
            let batteries = group.entities.filter { batteryFilter.matches($0, in: hass) }
            let entities = group.entities.filter { entityId in
                !batteryFilter.matches(entityId, in: hass) && HomeOtherDevices.primaryFilter.matches(entityId, in: hass)
            }
            guard !entities.isEmpty else {
                continue
            }
            let device = group.deviceId.flatMap { hass.devices[$0] }
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(device.map { $0.displayName ?? strings.unnamedDevice } ?? strings.others),
                "tap_action": device.flatMap { isAdmin ? navigate("/config/devices/device/\($0.id)") : nil } ?? .null,
                // The device's battery, when it has one, sits in the heading rather than in a tile.
                "badges": .array(batteries.prefix(1).map { entityId in
                    ["entity": .string(entityId), "type": "entity", "tap_action": ["action": "more-info"]]
                }),
            ]
            // Under its device's name a tile only needs the entity's own.
            let tiles = entities.map { tile($0).merging(["name": ["type": "entity"]]) }
            deviceSections.append(["type": "grid", "cards": .array([heading] + tiles)])
        }

        if !deviceSections.isEmpty {
            // An empty full-width heading, which starts the devices on a row of their own.
            sections.append([
                "type": "grid",
                "column_span": 3,
                "cards": [["type": "heading", "heading_style": "subtitle", "heading": ""]],
            ])
            sections.append(contentsOf: deviceSections)
        }

        if !automations.isEmpty {
            let heading: HADashboardValue = [
                "type": "heading",
                "heading": .string(strings.automations),
                "icon": "mdi:robot",
                "tap_action": isAdmin ? navigate("/config/automation/dashboard") : .null,
            ]
            sections.append(["type": "grid", "cards": .array([heading] + automations.map(tile))])
        }

        guard !sections.isEmpty else {
            return emptyState(area: area, showsButtons: isHomePanel && isAdmin, strings: strings)
        }

        // A single section takes the full width, so the header above it is not a narrow column.
        if sections.count == 1 {
            sections[0] = sections[0].merging(["column_span": 2])
        }

        return [
            "type": "sections",
            "header": ["badges_position": "bottom"],
            // Between two and three columns: the maximum also sets how wide the header is.
            "max_columns": .number(Double(min(max(sections.count, 2), 3))),
            "sections": .array(sections),
            "badges": .array(badges),
        ]
    }

    private static func emptyState(
        area: DashboardArea,
        showsButtons: Bool,
        strings: HomeDashboardStrings
    ) -> HADashboardValue {
        let buttons: HADashboardValue = [
            [
                "icon": "mdi:plus",
                "text": .string(strings.areaAddDevice),
                "appearance": "plain",
                "variant": "brand",
                "tap_action": ["action": "fire-dom-event", "home_panel": ["type": "add_integration"]],
            ],
            [
                "icon": "mdi:home-plus",
                "text": .string(strings.areaAssignDevice),
                "appearance": "plain",
                "variant": "brand",
                "tap_action": ["action": "navigate", "navigation_path": "/home/other-devices"],
            ],
        ]
        let icon = area.icon?.isEmpty == false ? area.icon : nil
        return [
            "type": "panel",
            "cards": [[
                "type": "empty-state",
                "icon": .string(icon ?? "mdi:shape-square-rounded-plus"),
                "content_only": true,
                "title": .string(strings.areaNoDevicesTitle),
                "content": .string(strings.areaNoDevicesContent),
                "buttons": showsButtons ? buttons : .null,
            ]],
        ]
    }
}
