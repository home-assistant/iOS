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

    // MARK: - Related

    @Test func relatedKindsAreTheServersInTheFrontendsOrder() {
        #expect(RelatedItemKind.allCases.map(\.rawValue) == [
            "entity", "device", "integration", "area", "group", "scene", "automation", "script",
        ])
    }

    @Test func entitiesOpenTheirDetailsAndTheRestTheirSettingsPage() {
        #expect(RelatedItemKind.allCases.filter(\.isEntity) == [.entity, .group, .scene, .automation, .script])
        #expect(RelatedItemKind.device.settingsPath(for: "abc") == "/config/devices/device/abc")
        #expect(RelatedItemKind.area.settingsPath(for: "kitchen") == "/config/areas/area/kitchen")
        #expect(RelatedItemKind.integration.settingsPath(for: "hue") == "/config/integrations/integration/hue")
        #expect(RelatedItemKind.allCases.filter(\.isEntity).allSatisfy { $0.settingsPath(for: "x") == nil })
    }

    // MARK: - Settings

    private func draft(_ fields: [String: Any]) -> EntitySettingsDraft {
        EntitySettingsDraft(entry: HADashboardValue(any: fields))
    }

    @Test func anEntryIsReadIntoADraft() {
        let draft = draft([
            "entity_id": "light.ceiling", "name": "Ceiling", "icon": "mdi:lamp", "area_id": "kitchen",
            "disabled_by": NSNull(), "hidden_by": "user",
        ])
        #expect(draft.name == "Ceiling")
        #expect(draft.icon == "mdi:lamp")
        #expect(draft.entityId == "light.ceiling")
        #expect(draft.areaId == "kitchen")
        #expect(draft.isEnabled)
        #expect(!draft.isVisible)
        #expect(draft.canChangeEnabled)
    }

    @Test func onlyWhatChangedIsSent() {
        let original = draft(["entity_id": "light.ceiling", "name": "Ceiling", "area_id": "kitchen"])
        #expect(original.changes(from: original).isEmpty)

        var changed = original
        changed.name = "  Big light "
        changed.entityId = "light.big"
        changed.areaId = nil
        changed.isVisible = false
        #expect(changed.changes(from: original) == [
            "name": .string("Big light"),
            "new_entity_id": .string("light.big"),
            "area_id": .null,
            "hidden_by": .string("user"),
        ])
    }

    @Test func anEmptyNameOrIconGoesBackToTheEntitysOwn() {
        let original = draft(["entity_id": "light.ceiling", "name": "Ceiling", "icon": "mdi:lamp"])
        var changed = original
        changed.name = ""
        changed.icon = " "
        #expect(changed.changes(from: original) == ["name": .null, "icon": .null])
    }

    @Test func enablingAndDisablingIsSaidAsTheUsers() {
        let original = draft(["entity_id": "light.ceiling"])
        var disabled = original
        disabled.isEnabled = false
        #expect(disabled.changes(from: original) == ["disabled_by": .string("user")])

        let off = draft(["entity_id": "light.ceiling", "disabled_by": "user"])
        var enabled = off
        enabled.isEnabled = true
        #expect(enabled.changes(from: off) == ["disabled_by": .null])
    }

    @Test func anEntityItsIntegrationDisabledCannotBeEnabledHere() {
        #expect(!draft(["entity_id": "light.ceiling", "disabled_by": "integration"]).canChangeEnabled)
        #expect(!draft(["entity_id": "light.ceiling", "disabled_by": "integration"]).isEnabled)
    }

    @Test func anEmptyEntityIdIsNotSent() {
        let original = draft(["entity_id": "light.ceiling"])
        var changed = original
        changed.entityId = ""
        #expect(changed.changes(from: original).isEmpty)
    }

    // MARK: - YAML

    @Test func aStateIsWrittenAsYAML() {
        let text = YAMLText.text([
            ("entity_id", "light.ceiling"),
            ("state", "on"),
            ("attributes", [
                "brightness": 180,
                "friendly_name": "Ceiling: big",
                "supported_color_modes": ["brightness", "color_temp"],
                "is_dimmable": true,
                "effect": NSNull(),
                "rgb_color": [Any](),
            ] as [String: Any]),
        ])
        #expect(text == """
        entity_id: light.ceiling
        state: "on"
        attributes:
          brightness: 180
          effect: null
          friendly_name: "Ceiling: big"
          is_dimmable: true
          rgb_color: []
          supported_color_modes:
            - brightness
            - color_temp
        """)
    }

    @Test func textThatWouldReadAsSomethingElseIsQuoted() {
        #expect(YAMLText.text([("a", "42")]) == "a: \"42\"")
        #expect(YAMLText.text([("a", "")]) == "a: \"\"")
        #expect(YAMLText.text([("a", "- dash")]) == "a: \"- dash\"")
        #expect(YAMLText.text([("a", "plain words")]) == "a: plain words")
        #expect(YAMLText.text([("a", "say \"hi\"")]) == "a: say \"hi\"")
        #expect(YAMLText.text([("a", nil)]) == "a: null")
    }

    @Test func listsOfMappingsHangTheirFirstPairOnTheDash() {
        let text = YAMLText.text([("forecast", [["temperature": 19, "condition": "rainy"] as [String: Any]])])
        #expect(text == """
        forecast:
          - condition: rainy
            temperature: 19
        """)
    }
}
