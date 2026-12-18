import HADashboardKit
import HADashboardStrategies
import SnapshotTesting
import Testing

/// What the strategies generate for the fixture homes, as JSON with sorted keys. The references in
/// `__Snapshots__` read like the configuration the frontend would build for the same home, so a
/// change to any strategy shows up there in review.
struct GeneratedDashboardSnapshotTests {
    private let options: HADashboardValue = ["type": "home", "home_panel": true]

    @Test func theHomeDashboardsViews() {
        let dashboard = HADashboardStrategyResolver(hass: FixtureHome.snapshot).homeDashboard(options: options)
        assertSnapshot(of: HADashboardValue.array(dashboard.views.map(\.raw)).prettyJSON, as: .lines)
    }

    @Test func everyViewOfTheHomeDashboard() {
        let resolver = HADashboardStrategyResolver(hass: FixtureHome.snapshot)
        for view in resolver.homeDashboard(options: options).views {
            assertSnapshot(of: resolver.view(view).raw.prettyJSON, as: .lines, named: view.id)
        }
    }

    @Test func theOverviewWithFavoritesSuggestionsAndAlerts() throws {
        let options: HADashboardValue = [
            "type": "home",
            "home_panel": true,
            "favorite_entities": ["lock.garage"],
            "alert_entities": [["entity": "binary_sensor.hallway_smoke"], ["entity": "lock.garage"]],
            "shortcuts": [
                ["type": "custom", "path": "/garden", "label": "Garden", "icon": "mdi:flower"],
                ["type": "summary", "key": "weather", "hidden": true],
            ],
        ]
        let resolver = HADashboardStrategyResolver(hass: FixtureHome.withPredictions)
        let overview = try #require(resolver.homeDashboard(options: options).views.first)
        assertSnapshot(of: resolver.view(overview).raw.prettyJSON, as: .lines)
    }

    @Test func everySummaryPanel() throws {
        let resolver = HADashboardStrategyResolver(hass: FixtureHome.snapshot)
        let options: HADashboardValue = [
            "favorite_entities": ["camera.driveway"],
            "alert_entities": [["entity": "binary_sensor.hallway_smoke"]],
        ]
        for panel in HADashboardStrategyResolver.summaryPanels.sorted() {
            let view = try #require(resolver.summaryView(panel: panel, options: panel == "security" ? options : [:]))
            assertSnapshot(of: view.raw.prettyJSON, as: .lines, named: panel)
        }
    }

    @Test func anEmptyHome() {
        let resolver = HADashboardStrategyResolver(hass: FixtureHome.empty)
        let views = resolver.homeDashboard(options: options).views
        assertSnapshot(of: HADashboardValue.array(views.map { resolver.view($0).raw }).prettyJSON, as: .lines)
    }
}
