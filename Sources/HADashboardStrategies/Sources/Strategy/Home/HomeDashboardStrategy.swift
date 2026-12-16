import Foundation
import HADashboardKit

/// Generates the built-in home dashboard: a port of the frontend's `home-dashboard-strategy`.
///
/// The dashboard it returns is a list of views that are strategies themselves: the overview, one
/// view per area, the media players and the devices in no area. Each is generated when it is
/// opened, see ``HADashboardStrategyResolver``.
enum HomeDashboardStrategy {
    static let type = "home"

    static func generate(
        config: HADashboardValue,
        hass: HomeAssistantSnapshot,
        strings: HomeDashboardStrings
    ) -> HADashboardValue {
        guard hass.isRunning else {
            return ["views": [["type": "sections", "sections": [["cards": [["type": "starting"]]]]]]]
        }
        guard !hass.isRecoveryMode else {
            return ["views": [["type": "sections", "sections": [["cards": [["type": "recovery-mode"]]]]]]]
        }

        let areaViews: [HADashboardValue] = hass.areas.map { area in
            [
                "title": .string(area.name),
                "path": .string(HomeAreaViewStrategy.path(forArea: area.areaId)),
                "subview": true,
                "strategy": [
                    "type": .string(HomeAreaViewStrategy.type),
                    "area": .string(area.areaId),
                    "climate_hidden_entities": config["climate_hidden_entities"] ?? .null,
                    "light_hidden_entities": config["light_hidden_entities"] ?? .null,
                    "security_hidden_entities": config["security_hidden_entities"] ?? .null,
                    "home_panel": config["home_panel"] ?? .null,
                ],
            ]
        }

        let mediaPlayersView: HADashboardValue = [
            "title": .string(strings.mediaPlayers),
            "path": .string(HomeMediaPlayersViewStrategy.path),
            "subview": true,
            "strategy": ["type": .string(HomeMediaPlayersViewStrategy.type)],
            "icon": .string(HomeSummary.mediaPlayers.icon),
        ]

        let otherDevicesView: HADashboardValue = [
            "title": .string(strings.devices),
            "path": .string(HomeOtherDevicesViewStrategy.path),
            "subview": true,
            "strategy": [
                "type": .string(HomeOtherDevicesViewStrategy.type),
                "home_panel": config["home_panel"] ?? .null,
            ],
            "icon": "mdi:devices",
        ]

        // The overview is handed the dashboard's whole configuration, under its own type.
        let overviewView: HADashboardValue = [
            "icon": "mdi:home",
            "path": .string(HomeOverviewViewStrategy.path),
            "strategy": config.merging(["type": .string(HomeOverviewViewStrategy.type)]),
        ]

        return ["views": .array([overviewView] + areaViews + [mediaPlayersView, otherDevicesView])]
    }
}
