import Foundation
@testable import HADashboardUI
import Testing

/// The screens behind the buttons of an entity's details: what they show and what they send.
@MainActor
struct MoreInfoScreensTests {
    // MARK: - Which buttons

    @Test func theScreensAreTheFrontends() {
        #expect(DashboardMoreInfoRoute.allCases.map(\.rawValue) == [
            "history",
            "settings",
            "related",
            "details",
            "add_to",
            "vacuum_clean_areas",
        ])
    }

    @Test func aDomainWithItsOwnDetailsHasAHistoryScreen() throws {
        let light = try #require(DashboardPreviewFixtures.entity("light.ceiling", "on"))
        #expect(DashboardMoreInfoHistorySections.hasOwnScreen(for: light))
        #expect(DashboardMoreInfoHistorySections.showsHistory(for: light, onOwnScreen: true))
        #expect(!DashboardMoreInfoHistorySections.showsHistory(for: light))
        // A sensor's history is under its row already, and a camera has none.
        let sensor = try #require(DashboardPreviewFixtures.entity("sensor.outside", "15"))
        #expect(!DashboardMoreInfoHistorySections.hasOwnScreen(for: sensor))
        let camera = try #require(DashboardPreviewFixtures.entity("camera.door", "idle"))
        #expect(!DashboardMoreInfoHistorySections.hasOwnScreen(for: camera))
    }

    // MARK: - Settings

    private func draft(_ fields: [String: Any]) -> EntitySettingsDraft {
        EntitySettingsDraft(entry: HADashboardValue(any: fields))
    }
}
