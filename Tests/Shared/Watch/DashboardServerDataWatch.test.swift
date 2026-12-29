import Foundation
import HAKit
@testable import Shared
import Testing

struct DashboardServerDataWatchTests {
    private static let responses: [String: HADashboardValue] = [
        DashboardServerData.Key.areas: [["area_id": "kitchen", "name": "Kitchen"]],
        DashboardServerData.Key.panels: ["light": ["component_name": "light", "url_path": "light"]],
        DashboardServerData.Key.prediction: ["entities": ["light.suggested"]],
        DashboardServerData.Key.systemData: [
            "home": [
                "favorite_entities": ["light.favorite"],
                "hide_welcome_message": true,
                "shortcuts": [["type": "custom", "path": "/energy"]],
            ],
            "security": ["favorite_entities": ["lock.front_door"]],
        ],
    ]

    @Test func overviewHasNoEntityTilesAboveTheSummaries() throws {
        var data = DashboardServerData()
        data.applyServer([DashboardServerData.Key.config: ["components": ["usage_prediction"], "state": "RUNNING"]])
        data.applyRegistries(Self.responses)
        let before = try overviewCards(from: data)
        #expect(before.contains { $0["entity"] == "light.favorite" })
        #expect(before.contains { $0["entity"] == "light.suggested" })

        data.hideHomeEntityTiles()
        let after = try overviewCards(from: data)
        #expect(!after.contains { $0["entity"] == "light.favorite" })
        #expect(!after.contains { $0["entity"] == "light.suggested" })
        #expect(after.contains { $0["summary"] == "light" })
        #expect(after.contains { $0["area"] == "kitchen" })
    }

    /// The cards of the overview, generated from this data as the watch does.
    private func overviewCards(from data: DashboardServerData) throws -> [HADashboardValue] {
        let entities = try ["light.favorite", "light.suggested"].map { entityId in
            try HAEntity(
                entityId: entityId,
                state: "on",
                lastChanged: .init(timeIntervalSince1970: 0),
                lastUpdated: .init(timeIntervalSince1970: 0),
                attributes: [:],
                context: .init(id: "", userId: nil, parentId: nil)
            )
        }
        let resolver = HADashboardStrategyResolver(hass: data.snapshot(states: Set(entities)))
        let overview = try #require(resolver.homeDashboard(options: data.strategyOptions).views.first)
        return resolver.view(overview).sections.flatMap(\.cards).map(\.raw)
    }

    @Test func suggestedEntitiesAreHiddenWithoutAnySettings() {
        var data = DashboardServerData()
        data.hideHomeEntityTiles()
        #expect(data.strategyOptions["hide_suggested_entities"] == true)
    }

    @Test func otherSettingsStay() {
        var data = DashboardServerData()
        data.applyRegistries(Self.responses)
        data.hideHomeEntityTiles()
        #expect(data.systemData(.home) == [
            "hide_welcome_message": true,
            "hide_suggested_entities": true,
            "shortcuts": [["type": "custom", "path": "/energy"]],
        ])
        #expect(data.systemData(.security) == ["favorite_entities": ["lock.front_door"]])
    }
}
