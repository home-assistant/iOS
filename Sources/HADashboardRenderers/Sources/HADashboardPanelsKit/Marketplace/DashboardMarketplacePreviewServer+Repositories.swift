import Foundation
import HADashboardUIKit

/// The invented repositories of the preview server.
extension DashboardMarketplacePreviewServer {
    private static func date(hoursAgo hours: Double) -> HADashboardValue {
        .string(ISO8601DateFormatter().string(from: DashboardSystemPreviewServer.now.addingTimeInterval(-hours * 3600)))
    }

    /// - Parameter fullName: like `owner/name`.
    private static func repository(
        id: String,
        name: String,
        fullName: String,
        type: MarketplaceRepositoryType,
        summary: String,
        _ fields: [String: HADashboardValue]
    ) -> HADashboardValue {
        let owner = fullName.split(separator: "/").first.map(String.init) ?? ""
        return .object([
            "id": .string(id), "name": .string(name), "full_name": .string(fullName),
            "category": .string(type.rawValue), "description": .string(summary), "authors": [.string("@" + owner)],
            "available_version": "1.0.0", "installed_version": "", "installed": false, "new": false,
            "pending_upgrade": false, "can_install": true, "custom": false, "config_flow": false,
            "domain": .null, "homeassistant": .null, "integration_categories": [], "topics": [], "downloads": 0,
            "stars": 0, "last_updated": date(hoursAgo: 24 * 40), "file_name": "", "local_path": "",
            "status": "default", "additional_info": "", "beta": false, "default_branch": "main", "issues": 0,
            "replaces_built_in": false, "update_entity_id": .null, "version_or_commit": "version",
        ]).merging(fields)
    }

    /// The repository a pasted address is added as.
    static func added(_ address: String, type: MarketplaceRepositoryType) -> HADashboardValue {
        let fullName = MarketplaceRepositoryLink(address)?.fullName ?? address
        return repository(
            id: "added-\(fullName.lowercased())",
            name: fullName.split(separator: "/").last.map(String.init) ?? fullName,
            fullName: fullName,
            type: type,
            summary: "",
            ["custom": true]
        )
    }

    public static let repositories: [HADashboardValue] = [
        repository(
            id: "solar-forecast",
            name: "Solar Forecast Plus",
            fullName: "sunny-labs/solar-forecast-plus",
            type: .integration,
            summary: "Predicts what your panels produce today and tomorrow, from the weather over your roof.",
            [
                "authors": ["@sunny-labs", "@mira-okafor"], "available_version": "v2.4.1",
                "installed_version": "v2.3.0", "installed": true, "pending_upgrade": true, "status": "pending-upgrade",
                "config_flow": true, "domain": "solar_forecast_plus", "homeassistant": "2026.10.0",
                "integration_categories": ["energy", "energy.solar"], "connectivity": ["cloud"], "downloads": 48210,
                "stars": 1834,
                "last_updated": date(hoursAgo: 30), "issues": 12,
                "update_entity_id": .string(DashboardMarketplacePreviewFixtures.updateEntityId),
                "additional_info": .string(readme),
            ]
        ),
        repository(
            id: "tide-clock",
            name: "Tide Clock",
            fullName: "harbour-tools/tide-clock",
            type: .integration,
            summary: "High and low water for the harbour nearest to you.",
            [
                "available_version": "1.2.0", "installed_version": "1.2.0", "installed": true,
                "status": "pending-restart", "config_flow": true, "domain": "tide_clock",
                "integration_categories": ["outdoor"], "downloads": 3120, "stars": 214,
                "last_updated": date(hoursAgo: 24 * 9),
            ]
        ),
        repository(
            id: "garden-irrigation",
            name: "Garden Irrigation",
            fullName: "greenthumb/garden-irrigation",
            type: .integration,
            summary: "Waters each bed for as long as it needs, and not at all when rain is on its way.",
            [
                "available_version": "1.9.0", "installed_version": "1.8.0", "installed": true, "pending_upgrade": true,
                "status": "pending-upgrade", "config_flow": true, "domain": "garden_irrigation",
                "integration_categories": ["outdoor.garden"], "connectivity": ["bluetooth"], "downloads": 9875,
                "stars": 642,
                "last_updated": date(hoursAgo: 24 * 3),
            ]
        ),
        repository(
            id: "compact-climate",
            name: "Compact Climate Card",
            fullName: "cards-by-lena/compact-climate-card",
            type: .plugin,
            summary: "A thermostat in one row, with its modes a tap away.",
            [
                "available_version": "3.1.0", "installed_version": "3.1.0", "installed": true, "status": "installed",
                "downloads": 120_400, "stars": 2310, "last_updated": date(hoursAgo: 24 * 21),
                "file_name": "compact-climate-card.js", "local_path": "/config/www/community/compact-climate-card",
                "additional_info": "# Compact Climate Card\n\nPut `type: custom:compact-climate` on a dashboard.",
            ]
        ),
        repository(
            id: "nordic-night",
            name: "Nordic Night",
            fullName: "themes-of-the-north/nordic-night",
            type: .theme,
            summary: "A calm dark theme in blues and greys.",
            [
                "available_version": "0.9.2", "installed_version": "0.9.2", "installed": true, "status": "installed",
                "stars": 418, "last_updated": date(hoursAgo: 24 * 120),
            ]
        ),
        repository(
            id: "bin-day",
            name: "Bin Day",
            fullName: "oscar-wren/bin-day",
            type: .integration,
            summary: "Which bin goes out tonight.",
            [
                "available_version": "0.4.0", "new": true, "status": "new", "config_flow": true, "domain": "bin_day",
                "downloads": 86, "stars": 23, "last_updated": date(hoursAgo: 5), "issues": 1,
                "additional_info": "# Bin Day\n\nReminds you the evening before.",
            ]
        ),
        repository(
            id: "energy-flow",
            name: "Energy Flow Card",
            fullName: "cards-by-lena/energy-flow-card",
            type: .plugin,
            summary: "Shows where your energy comes from and where it goes, as it happens.",
            [
                "available_version": "5.0.3", "downloads": 310_922, "stars": 4120,
                "last_updated": date(hoursAgo: 24 * 2), "file_name": "energy-flow-card.js",
            ]
        ),
        repository(
            id: "weather-radar",
            name: "Weather Radar Pro",
            fullName: "cloudwatchers/weather-radar-pro",
            type: .integration,
            summary: "Rain radar for the next two hours.",
            [
                "available_version": "4.0.0", "can_install": false, "homeassistant": "2027.2.0", "config_flow": true,
                "domain": "weather_radar_pro", "integration_categories": ["outdoor"], "downloads": 20133,
                "stars": 988, "last_updated": date(hoursAgo: 24),
            ]
        ),
        repository(
            id: "shopping-templates",
            name: "Shopping Templates",
            fullName: "oscar-wren/shopping-templates",
            type: .template,
            summary: "Macros that sort a shopping list by aisle.",
            ["available_version": "1.1.0", "stars": 57]
        ),
        repository(
            id: "sun-extended",
            name: "Sun Extended",
            fullName: "mira-okafor/sun-extended",
            type: .integration,
            summary: "The sun integration with golden hour and moonrise.",
            [
                "available_version": "2.0.0", "custom": true, "config_flow": true, "domain": "sun",
                "replaces_built_in": true, "stars": 12, "last_updated": date(hoursAgo: 24 * 14),
            ]
        ),
        repository(
            id: "door-chimes",
            name: "Door Chimes",
            fullName: "mira-okafor/door-chimes",
            type: .integration,
            summary: "Plays a chime for each door.",
            [
                "available_version": "1.0.1", "installed_version": "1.0.1", "installed": true, "status": "installed",
                "custom": true, "domain": "door_chimes", "stars": 3, "last_updated": date(hoursAgo: 24 * 60),
            ]
        ),
    ]

    public static let releases: HADashboardValue = [
        [
            "tag": "v2.5.0b1", "name": "2.5.0 beta 1", "published_at": date(hoursAgo: 8), "prerelease": true,
        ],
        [
            "tag": "v2.4.1", "name": "v2.4.1", "published_at": date(hoursAgo: 30), "prerelease": false,
        ],
        [
            "tag": "v2.4.0", "name": "Tomorrow at a glance", "published_at": date(hoursAgo: 24 * 12),
            "prerelease": false,
        ],
        [
            "tag": "v2.3.0", "name": "", "published_at": date(hoursAgo: 24 * 47), "prerelease": false,
        ],
    ]

    static let readme = """
    # Solar Forecast Plus

    [![Release](https://img.shields.io/badge/release-2.4.1-blue.svg)](https://github.com/sunny-labs/solar-forecast-plus)

    Predicts what your panels **produce today and tomorrow**, from the weather over your roof.

    ## What you get

    - Power now, and for the next 48 hours
    - Energy for today and tomorrow
    - A sensor for the best hour to run the washing machine

    ## Setting it up

    1. Install it from the Marketplace.
    2. Set it up, once for each roof.

    | Option | What it does |
    | --- | --- |
    | Tilt | The angle of the panels |
    | Peak power | What they produce at most |

    ```yaml
    sensor.solar_forecast_today:
      friendly_name: Solar today
    ```

    See [the documentation](docs/README.md) for more.
    """
}
