import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// Whatever draws the dashboards generates them the same way, from the server's answers.
@MainActor
struct DashboardGeneratorTests {
    private typealias Key = DashboardServerData.Key

    private func data(panels: HADashboardValue) -> DashboardServerData {
        var data = DashboardServerData()
        data.applyServer([Key.config: ["components": ["light"], "state": "RUNNING"]])
        data.applyRegistries([
            Key.areas: [["area_id": "kitchen", "name": "Kitchen"]],
            Key.entities: ["entities": [["ei": "light.counter"]]],
            Key.panels: panels,
        ])
        return data
    }

    private func context() throws -> DashboardContext {
        let light = try #require(Fixtures.entity("light.counter", "on", ["friendly_name": "Counter"]))
        return DashboardContext(states: DashboardStateStore(entities: [light]))
    }

    @Test func theHomeDashboardIsGeneratedAndItsViewsWhenAskedFor() throws {
        let context = try context()
        let data = data(panels: ["light": ["component_name": "light"]])
        let generator = DashboardGenerator()
        #expect(generator.home == nil)

        generator.regenerate(context: context, data: data, fallbackLanguage: "en")

        let home = try #require(generator.home)
        let first = try #require(home.views.first)
        let view = try #require(generator.view(atPath: first.id, context: context, data: data))
        #expect(view.strategy == nil)
        // Asked again, the same view.
        #expect(generator.view(atPath: first.id, context: context, data: data) == view)
        #expect(generator.view(atPath: "nowhere", context: context, data: data) == nil)
        // The context reads the registries it was generated from.
        #expect(context.hass.panels.contains("light"))
    }

    @Test func aSummaryPanelIsAViewOnlyOnAServerThatHasIt() throws {
        let context = try context()
        let generator = DashboardGenerator()

        let with = data(panels: ["light": ["component_name": "light"]])
        generator.regenerate(context: context, data: with, fallbackLanguage: "en")
        #expect(generator.isSummaryPanel("light", context: context))
        #expect(generator.view(atPath: "light", context: context, data: with) != nil)

        let without = data(panels: [:])
        generator.regenerate(context: context, data: without, fallbackLanguage: "en")
        #expect(!generator.isSummaryPanel("light", context: context))
    }

    @Test func aUserDashboardIsDrawnWhenItIsWrittenOutOrGeneratedByAKnownStrategy() throws {
        let context = try context()
        let generator = DashboardGenerator()

        let written: HADashboardValue = ["views": [["title": "Rooms", "cards": []]]]
        #expect(generator.userDashboard(from: written, context: context)?.views.first?.title == "Rooms")
        let webpage: HADashboardValue = ["strategy": ["type": "iframe", "url": "https://example.com"]]
        #expect(generator.userDashboard(from: webpage, context: context) != nil)
        let map: HADashboardValue = ["strategy": ["type": "map"]]
        #expect(generator.userDashboard(from: map, context: context) == nil)
    }
}
