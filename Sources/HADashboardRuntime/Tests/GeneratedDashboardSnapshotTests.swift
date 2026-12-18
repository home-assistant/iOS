import Foundation
@testable import HADashboardRuntime
import SnapshotTesting
import Testing

/// What the generator makes of a family house's server: every view of the home dashboard and
/// each summary panel, as the configuration a renderer is handed.
///
/// The references are JSON, so a change to a strategy shows as a diff of the cards it now puts
/// where. They do not depend on the device or OS they were recorded on (an iPhone 17 Pro
/// simulator running iOS 27.2). To record, set `SNAPSHOT_TESTING_RECORD=all` in the test
/// scheme's environment, run the tests once, and run them again without it to confirm them.
@MainActor
struct GeneratedDashboardSnapshotTests {
    private let context = ServerFixtures.context()
    private let data = ServerFixtures.data
    private let generator = DashboardGenerator()

    init() {
        generator.regenerate(context: context, data: data, fallbackLanguage: "en")
    }

    @Test func theHomeHasAViewForTheOverviewEachAreaAndWhatIsLeft() throws {
        let home = try #require(generator.home)

        assertSnapshot(of: home.views.compactMap(\.path), as: .dump)
    }

    @Test func eachViewOfTheHome() throws {
        let home = try #require(generator.home)
        for path in home.views.compactMap(\.path) {
            let view = try #require(generator.view(atPath: path, context: context, data: data))
            assertSnapshot(of: view.raw, as: .dashboardJSON, named: path)
        }
    }

    @Test func eachSummaryPanel() throws {
        for panel in HADashboardStrategyResolver.summaryPanels.sorted() {
            let view = try #require(generator.view(atPath: panel, context: context, data: data))
            assertSnapshot(of: view.raw, as: .dashboardJSON, named: panel)
        }
    }

    @Test func aUserDashboardWithAStrategyForEachArea() throws {
        let configuration: HADashboardValue = [
            "title": "Rooms",
            "views": [
                ["title": "Living room", "strategy": ["type": "area", "area": "living_room"]],
                [
                    "title": "Kitchen",
                    "cards": [["type": "tile", "entity": "light.kitchen"], ["type": "custom:mushroom-card"]],
                ],
            ],
        ]

        let dashboard = try #require(generator.userDashboard(from: configuration, context: context))

        assertSnapshot(of: .array(dashboard.views.map(\.raw)), as: .dashboardJSON)
    }
}
