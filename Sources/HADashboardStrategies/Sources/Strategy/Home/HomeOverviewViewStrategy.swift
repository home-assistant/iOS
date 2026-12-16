import Foundation
import HADashboardKit

/// Generates the overview of the home dashboard: favorites, summaries and the areas floor by floor.
/// A port of the frontend's `home-overview-view-strategy`.
enum HomeOverviewViewStrategy {
    static let type = "home-overview"
    static let path = "overview"

    private static let maxColumns = 3
    /// The fewest tile-sized slots the favorites section fills with suggestions.
    private static let minimumCommonControls = 8

    static func generate(
        config: LovelaceValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> LovelaceValue {
        let isHomePanel = config["home_panel"]?.boolValue ?? false
        let isAdmin = hass.user?.isAdmin ?? false
        let allEntities = hass.entityIds

        let floorsSections = floorsSections(hass: hass, strings: strings, allEntities: allEntities)
        let favoritesSection = favoritesSection(config: config, hass: hass, strings: strings)
        let summaries = SummaryCards(config: config, hass: hass, strings: strings, allEntities: allEntities)

        let summaryHeading: LovelaceValue = [
            "type": "heading",
            "heading": .string(strings.summaries),
            "heading_style": "title",
        ]

        let alertEntities = SecurityAlertEntity.list(from: config["alert_entities"])
        let alertSeverityEntities = alertEntities.filter { $0.resolvedSeverity(in: hass) == .alert }
        let alertActiveConditions: [LovelaceValue] = alertSeverityEntities.map { alert in
            let states = SecurityAlertEntity.activeStates(for: alert.entity)
            return [
                "condition": "and",
                "conditions": [[
                    "condition": "state",
                    "entity": .string(alert.entity),
                    "state": states.count == 1 ? .string(states[0]) : LovelaceValue(states),
                ]],
            ]
        }
        let anyAlertActive: LovelaceValue = ["condition": "or", "conditions": .array(alertActiveConditions)]

        let alertsCard: LovelaceValue? = alertSeverityEntities.isEmpty ? nil : [
            "type": "home-summary",
            "summary": "alerts",
            "alert_entities": .array(alertSeverityEntities.map(\.value)),
            "tap_action": ["action": "navigate", "navigation_path": "/security?historyBack=1"],
            "visibility": [anyAlertActive],
        ]

        let smallScreen = LovelaceStrategyCards.smallScreenCondition
        let largeScreen = LovelaceStrategyCards.largeScreenCondition

        // On a phone the alerts and summaries are sections of their own; on a wide screen they move
        // to the sidebar.
        let mobileAlertsSection: LovelaceValue? = alertsCard.map { card in
            [
                "type": "grid",
                "column_span": .number(Double(maxColumns)),
                "visibility": [smallScreen],
                "cards": [card.merging(["grid_options": ["columns": 6]])],
            ]
        }
        let mobileSummarySection: LovelaceValue? = summaries.cards.isEmpty ? nil : [
            "type": "grid",
            "column_span": .number(Double(maxColumns)),
            "visibility": [smallScreen],
            "cards": .array(
                [summaryHeading] + summaries.cards.map { $0.merging(["grid_options": ["columns": 6]]) }
            ),
        ]
        let sidebarSection: LovelaceValue? = summaries.cards.isEmpty && alertsCard == nil ? nil : [
            "type": "grid",
            "cards": .array(
                [summaryHeading.merging(["grid_options": ["rows": "auto"]])]
                    + (alertsCard.map { [$0.merging(["grid_options": ["columns": 12]])] } ?? [])
                    + summaries.cards.map { $0.merging(["grid_options": ["columns": 12]]) }
            ),
        ]

        let emptyStateCard = emptyStateCard(showsButtons: isHomePanel && isAdmin, strings: strings)

        // Nothing at all to show: the empty state fills the view.
        if floorsSections.isEmpty, alertsCard == nil, favoritesSection == nil, !summaries.hasVisibleCards {
            return ["type": "panel", "cards": [emptyStateCard]]
        }

        // Only alerts: the empty state shows while none of them is active.
        let isOnlyAlerts = floorsSections.isEmpty && favoritesSection == nil && !summaries.hasVisibleCards
            && !alertSeverityEntities.isEmpty
        let emptyStateSection: LovelaceValue? = !isOnlyAlerts ? nil : [
            "type": "grid",
            "column_span": .number(Double(maxColumns)),
            "cards": [[
                "type": "conditional",
                "conditions": [["condition": "not", "conditions": [anyAlertActive]]],
                "card": emptyStateCard,
            ]],
        ]

        let sections = [emptyStateSection, mobileAlertsSection, favoritesSection, mobileSummarySection]
            .compactMap { $0 } + floorsSections

        let hidesWelcome = config["hide_welcome_message"]?.boolValue ?? false
        let header: LovelaceValue? = hidesWelcome ? nil : [
            "layout": "responsive",
            "card": [
                "type": "markdown",
                "text_only": true,
                "content": .string("## " + strings.welcomeUser.replacingOccurrences(of: "{user}", with: "{{ user }}")),
            ],
        ]

        return [
            "type": "sections",
            "max_columns": .number(Double(maxColumns)),
            "sections": .array(sections),
            "header": header ?? .null,
            "sidebar": sidebarSection.map { ["sections": [$0], "visibility": [largeScreen]] } ?? .null,
        ]
    }

    // MARK: - Areas

    private static func areaCard(_ areaId: String, hass: HomeAssistantSnapshot) -> LovelaceValue {
        let hasTemperature = hass.area(areaId)?.temperatureEntityId?.isEmpty == false
        return [
            "type": "area",
            "area": .string(areaId),
            "display_type": "compact",
            "sensor_classes": hasTemperature ? ["temperature"] : [],
            "tap_action": [
                "action": "navigate",
                "navigation_path": .string(HomeAreaViewStrategy.path(forArea: areaId)),
            ],
            "vertical": true,
            "grid_options": ["rows": 2, "columns": 4],
        ]
    }

    /// One section per floor, then one for the areas on no floor and the devices in no area.
    private static func floorsSections(
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings,
        allEntities: [String]
    ) -> [LovelaceValue] {
        let home = AreasFloorHierarchy(floors: hass.floors, areas: hass.areas)
        let floorCount = home.floors.count + (home.areas.isEmpty ? 0 : 1)
        var sections: [LovelaceValue] = []

        for floorStructure in home.floors where !floorStructure.areas.isEmpty {
            guard let floor = hass.floor(floorStructure.id) else {
                continue
            }
            let heading: LovelaceValue = [
                "type": "heading",
                "heading": .string(floorCount > 1 ? floor.name : strings.areas),
                "heading_style": "title",
                "icon": .string(floor.displayIcon),
            ]
            sections.append([
                "type": "grid",
                "column_span": .number(Double(maxColumns)),
                "cards": .array([heading] + floorStructure.areas.map { areaCard($0, hass: hass) }),
            ])
        }

        // The devices tile only shows when its view has something in it: primary entities that are
        // in no area and belong to a device.
        let hasOtherDevices = allEntities.contains { entityId in
            HomeOtherDevices.filters.contains { $0.matches(entityId, in: hass) }
                && HomeOtherDevices.primaryFilter.matches(entityId, in: hass)
                && hass.context(of: entityId).device != nil
        }

        guard !home.areas.isEmpty || hasOtherDevices else {
            return sections
        }

        var cards = home.areas.map { areaCard($0, hass: hass) }
        if hasOtherDevices {
            cards.append([
                "type": "tile",
                // The home zone stands in for "no area": it is the one entity every server has.
                "entity": "zone.home",
                "vertical": true,
                "name": .string(strings.devices),
                "icon": "mdi:devices",
                "hide_state": true,
                "tap_action": [
                    "action": "navigate",
                    "navigation_path": .string(HomeOtherDevicesViewStrategy.path),
                ],
                "grid_options": ["rows": 2, "columns": 4],
            ])
        }

        let hasNoOtherAreas = home.areas.isEmpty
        let hasNoFloor = home.floors.isEmpty
        let heading: String?
        if hasNoFloor, hasNoOtherAreas {
            heading = nil
        } else if hasNoFloor {
            heading = strings.areas
        } else if hasNoOtherAreas {
            heading = strings.devices
        } else {
            heading = strings.otherAreas
        }
        let headingCards: [LovelaceValue] = heading.map { heading in
            [["type": "heading", "heading": .string(heading), "heading_style": "title"]]
        } ?? []

        sections.append([
            "type": "grid",
            "column_span": .number(Double(maxColumns)),
            "cards": .array(headingCards + cards),
        ])
        return sections
    }

    // MARK: - Favorites

    private static func favoritesSection(
        config: LovelaceValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> LovelaceValue? {
        let favorites = (config["favorite_entities"]?.stringArrayValue ?? []).filter { hass.states[$0] != nil }
        let heading: LovelaceValue = [
            "type": "heading",
            "heading": .string(strings.favorites),
            "heading_style": "title",
            "visibility": [LovelaceStrategyCards.largeScreenCondition],
            "grid_options": ["rows": "auto"],
        ]

        if config["hide_suggested_entities"]?.boolValue != true {
            let pinnedSize = favorites.reduce(0) { $0 + LovelaceStrategyCards.favoriteSize($1) }
            let result = CommonControlsSectionStrategy.generate(
                limit: max(minimumCommonControls, pinnedSize),
                includedEntities: favorites,
                hideEmpty: true,
                heading: heading,
                hass: hass,
                strings: strings
            )
            return result.isDisabled ? nil : result.section.merging(["column_span": .number(Double(maxColumns))])
        }
        guard !favorites.isEmpty else {
            return nil
        }
        return [
            "type": "grid",
            "column_span": .number(Double(maxColumns)),
            "cards": .array([heading] + favorites.map(LovelaceStrategyCards.favorite)),
        ]
    }

    // MARK: - Empty state

    private static func emptyStateCard(showsButtons: Bool, strings: HomeDashboardStrings) -> LovelaceValue {
        let buttons: LovelaceValue = [
            [
                "icon": "mdi:plus",
                "text": .string(strings.welcomeAddDevice),
                "appearance": "filled",
                "variant": "brand",
                "tap_action": ["action": "fire-dom-event", "home_panel": ["type": "add_integration"]],
            ],
            [
                "icon": "mdi:home-edit",
                "text": .string(strings.welcomeEditAreas),
                "appearance": "plain",
                "variant": "brand",
                "tap_action": ["action": "navigate", "navigation_path": "/config/areas/dashboard"],
            ],
        ]
        return [
            "type": "empty-state",
            "icon": "mdi:home-assistant",
            "content_only": true,
            "title": .string(strings.welcomeTitle),
            "content": .string(strings.welcomeContent),
            "buttons": showsButtons ? buttons : .null,
        ]
    }

    // MARK: - Summaries

    /// The row of summaries and shortcuts, in the order the user arranged it.
    private struct SummaryCards {
        let cards: [LovelaceValue]
        /// Whether any card always shows. The repairs, updates and discovered-devices cards hide
        /// themselves while they have nothing to count, so they do not make a view non-empty.
        let hasVisibleCards: Bool

        init(
            config: LovelaceValue,
            hass: HomeAssistantSnapshot,
            strings: HomeDashboardStrings,
            allEntities: [String]
        ) {
            let isHomePanel = config["home_panel"]?.boolValue ?? false
            func hidden(_ key: String) -> [String] {
                config[key]?.stringArrayValue ?? []
            }
            func hiddenValue(_ key: String) -> LovelaceValue {
                let entities = hidden(key)
                return entities.isEmpty ? .null : LovelaceValue(entities)
            }
            func navigate(_ path: String) -> LovelaceValue {
                ["action": "navigate", "navigation_path": .string(path)]
            }
            /// The maintenance and energy panels are told where "back" leads when opened from the
            /// home panel.
            func panelPath(_ panel: String) -> String {
                isHomePanel ? "/\(panel)?historyBack=1&backPath=/home" : "/\(panel)?historyBack=1"
            }

            let alertEntities = config["alert_entities"]?.arrayValue ?? []
            let energy = hass.energyPreferences

            var cards: [LovelaceValue] = [
                // Each of these three is for administrators only and hides itself while empty.
                ["type": "repairs", "hide_empty": true, "tap_action": navigate("/config/repairs?historyBack=1")],
                ["type": "updates", "hide_empty": true, "tap_action": navigate("/config/updates?historyBack=1")],
                ["type": "discovered-devices", "hide_empty": true],
            ]
            let systemCardCount = cards.count

            for item in HomeShortcutItem.resolve(config["shortcuts"]) {
                switch item {
                case let .summary(key, isHidden):
                    guard !isHidden, let card = Self.summaryCard(
                        key: key,
                        hass: hass,
                        strings: strings,
                        allEntities: allEntities,
                        hidden: hidden,
                        hiddenValue: hiddenValue,
                        navigate: navigate,
                        panelPath: panelPath,
                        alertEntities: alertEntities,
                        energy: energy
                    ) else {
                        continue
                    }
                    cards.append(card)
                case let .custom(path, label, icon, color):
                    cards.append([
                        "type": "shortcut",
                        "label": LovelaceValue(label),
                        "icon": LovelaceValue(icon),
                        "color": LovelaceValue(color),
                        "tap_action": navigate(path),
                    ])
                }
            }
            self.cards = cards
            self.hasVisibleCards = cards.count > systemCardCount
        }

        // swiftlint:disable:next function_parameter_count
        private static func summaryCard(
            key: String,
            hass: HomeAssistantSnapshot,
            strings: HomeDashboardStrings,
            allEntities: [String],
            hidden: (String) -> [String],
            hiddenValue: (String) -> LovelaceValue,
            navigate: (String) -> LovelaceValue,
            panelPath: (String) -> String,
            alertEntities: [LovelaceValue],
            energy: DashboardEnergyPreferences?
        ) -> LovelaceValue? {
            switch key {
            case "light":
                guard hass.panels.contains("light"),
                      !HomeSummary.light.filters.find(in: hass, excluding: hidden("light_hidden_entities")).isEmpty else {
                    return nil
                }
                return [
                    "type": "home-summary",
                    "summary": "light",
                    "hidden_entities": hiddenValue("light_hidden_entities"),
                    "tap_action": navigate("/light?historyBack=1"),
                ]
            case "climate":
                let hiddenEntities = hidden("climate_hidden_entities")
                // An area's temperature or humidity sensor is enough to have a climate summary.
                let hasAreaSensor = hass.areas.contains { area in
                    [area.temperatureEntityId, area.humidityEntityId].compactMap { $0 }.contains { entityId in
                        hass.states[entityId] != nil && !hiddenEntities.contains(entityId)
                    }
                }
                guard hass.panels.contains("climate"),
                      hasAreaSensor || !HomeSummary.climate.filters.find(in: hass, excluding: hiddenEntities).isEmpty else {
                    return nil
                }
                return [
                    "type": "home-summary",
                    "summary": "climate",
                    "hidden_entities": hiddenValue("climate_hidden_entities"),
                    "tap_action": navigate("/climate?historyBack=1"),
                ]
            case "security":
                let found = HomeSummary.security.filters.find(
                    in: hass,
                    excluding: hidden("security_hidden_entities")
                )
                guard hass.panels.contains("security"), !found.isEmpty else {
                    return nil
                }
                return [
                    "type": "home-summary",
                    "summary": "security",
                    "hidden_entities": hiddenValue("security_hidden_entities"),
                    "tap_action": navigate("/security?historyBack=1"),
                    "alert_entities": alertEntities.isEmpty ? .null : .array(alertEntities),
                ]
            case "media_players":
                guard !HomeSummary.mediaPlayers.filters.find(among: allEntities, in: hass).isEmpty else {
                    return nil
                }
                return [
                    "type": "home-summary",
                    "summary": "media_players",
                    "tap_action": navigate(HomeMediaPlayersViewStrategy.path),
                ]
            case "maintenance":
                let batteries = energy?.homeBatteryStateOfChargeEntities ?? []
                let found = HomeSummary.maintenance.filters
                    .find(in: hass, excluding: hidden("maintenance_hidden_entities"))
                    .filter {
                        !HomeSummaryCalculator.isExcludedFromMaintenance($0, hass: hass, homeBatteries: batteries)
                    }
                guard hass.panels.contains("maintenance"), !found.isEmpty else {
                    return nil
                }
                return [
                    "type": "home-summary",
                    "summary": "maintenance",
                    "hidden_entities": hiddenValue("maintenance_hidden_entities"),
                    "tap_action": navigate(panelPath("maintenance")),
                ]
            case "weather":
                let filter = EntityFilter(domain: ["weather"], entityCategory: ["none"])
                guard let weather = allEntities.first(where: { filter.matches($0, in: hass) }) else {
                    return nil
                }
                return [
                    "type": "tile",
                    "entity": .string(weather),
                    "name": .string(strings.weather),
                    "state_content": ["temperature", "state"],
                ]
            case "energy":
                guard hass.panels.contains("energy"), energy?.hasGridConsumption == true else {
                    return nil
                }
                return [
                    "type": "home-summary",
                    "summary": "energy",
                    "tap_action": navigate(panelPath("energy")),
                ]
            default:
                return nil
            }
        }
    }
}
