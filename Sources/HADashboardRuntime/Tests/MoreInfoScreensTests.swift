import Foundation
@testable import HADashboardRuntime
import Testing

/// The screens behind the buttons of an entity's details: what they show and what they send.
@MainActor
struct MoreInfoScreensTests {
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

    private func draft(_ fields: [String: Any], unit: String? = nil) -> EntitySettingsDraft {
        EntitySettingsDraft(entry: HADashboardValue(any: fields), unitOfMeasurement: unit)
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
        #expect(!draft.isMainEntity)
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

    @Test func theNameStartsAsTheIntegrationsAndThatOneIsNotSaved() {
        let original = draft(["entity_id": "sensor.power", "original_name": "Power"])
        #expect(original.name == "Power")
        #expect(!original.canRestoreName)

        var renamed = original
        renamed.name = "Oven power"
        #expect(renamed.canRestoreName)
        #expect(renamed.changes(from: original) == ["name": .string("Oven power")])

        renamed.restoreName()
        #expect(renamed.name == "Power")
        #expect(renamed.changes(from: original).isEmpty)
        // Typing the integration's own name back is no name of the user's either.
        let own = draft(["entity_id": "sensor.power", "name": "Oven power", "original_name": "Power"])
        var typedBack = own
        typedBack.name = "Power"
        #expect(typedBack.changes(from: own) == ["name": .null])
    }

    @Test func anEntityOfADeviceWithNoNameIsItsMainEntity() {
        let main = draft(["entity_id": "light.lamp", "device_id": "lamp"])
        #expect(main.isMainEntity)
        #expect(!main.hasOwnName)
        #expect(main.mustUseDeviceArea)
        // Without a device there is nothing to be the main entity of.
        #expect(!draft(["entity_id": "light.lamp"]).isMainEntity)
        #expect(!draft(["entity_id": "light.lamp", "device_id": "lamp", "original_name": "Glow"]).isMainEntity)

        // Given a name it stops being one, and can be somewhere of its own.
        var named = main
        named.setMainEntity(false)
        named.name = "Reading light"
        #expect(named.hasOwnName)
        #expect(!named.mustUseDeviceArea)
        #expect(named.changes(from: main) == ["name": .string("Reading light")])
    }

    @Test func makingANamedEntityTheMainOneTakesItsNameAndItsArea() {
        let original = draft([
            "entity_id": "light.lamp", "device_id": "lamp", "original_name": "Glow", "area_id": "kitchen",
        ])
        var main = original
        main.setMainEntity(true)
        // An empty name is what says "none" where the integration would give one.
        #expect(main.changes(from: original) == ["name": .string(""), "area_id": .null])

        let userNamed = draft(["entity_id": "light.lamp", "device_id": "lamp", "name": "Reading light"])
        var cleared = userNamed
        cleared.setMainEntity(true)
        #expect(cleared.changes(from: userNamed) == ["name": .null])
    }

    @Test func aMainEntityThatHadAnAreaKeepsItUntilTheSwitchIsTouched() {
        let original = draft(["entity_id": "light.lamp", "device_id": "lamp", "area_id": "kitchen"])
        #expect(original.isMainEntity)
        #expect(!original.mustUseDeviceArea)
        #expect(original.changes(from: original).isEmpty)

        var touched = original
        touched.setMainEntity(true)
        #expect(touched.mustUseDeviceArea)
        #expect(touched.changes(from: original) == ["area_id": .null])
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

    // MARK: - What a kind of entity adds

    @Test func aCoverAndABinarySensorCanBeShownAsSomethingElse() {
        #expect(draft(["entity_id": "cover.door"]).showsType)
        #expect(draft(["entity_id": "binary_sensor.door", "platform": "template"]).showsType)
        // One set up from the interface has its type among its own options.
        #expect(!draft(["entity_id": "binary_sensor.door", "platform": "template", "config_entry_id": "abc"]).showsType)
        #expect(!draft(["entity_id": "sensor.door"]).showsType)

        let original = draft(["entity_id": "binary_sensor.door", "original_device_class": "door"])
        #expect(original.effectiveDeviceClass == "door")
        var changed = original
        changed.deviceClass = "window"
        #expect(changed.effectiveDeviceClass == "window")
        #expect(changed.changes(from: original) == ["device_class": .string("window")])
        let overridden = draft(["entity_id": "binary_sensor.door", "device_class": "window"])
        var back = overridden
        back.deviceClass = nil
        #expect(back.changes(from: overridden) == ["device_class": .null])
    }

    @Test func theTypesOfTheSameKindComeFirst() {
        let door = EntityTypeOptions.options(for: .binarySensor, originalDeviceClass: "door")
        #expect(door.related == ["window", "door", "garage_door", "opening"])
        #expect(door.others.first == "lock")
        #expect(door.others.count == 25)
        let plain = EntityTypeOptions.options(for: .cover, originalDeviceClass: nil)
        #expect(plain.related.isEmpty)
        #expect(plain.others.count == 10)
        #expect(EntityTypeOptions.options(for: .light, originalDeviceClass: nil).others.isEmpty)
    }

    @Test func aSensorsUnitAndPrecisionAreItsDomainsOptions() {
        let original = draft([
            "entity_id": "sensor.outside",
            "original_device_class": "temperature",
            "options": ["sensor": ["suggested_display_precision": 1, "display_precision": 2], "conversation": [:]],
        ], unit: "°C")
        #expect(original.precision == 2)
        #expect(original.suggestedPrecision == 1)
        #expect(original.unitOfMeasurement == "°C")
        #expect(original.showsUnit(convertibleUnits: ["K", "°C", "°F"]))
        #expect(!original.showsUnit(convertibleUnits: []))
        #expect(original.showsPrecision(attributes: [:]))
        #expect(EntitySettingsDraft.precisions == [0, 1, 2, 3, 4, 5, 6])

        var changed = original
        changed.unitOfMeasurement = "°F"
        changed.precision = nil
        #expect(changed.changes(from: original) == [
            "options_domain": "sensor",
            // The options it had, with the unit in and the precision out.
            "options": ["suggested_display_precision": 1, "unit_of_measurement": "°F"],
        ])
    }

    @Test func onlyASensorThatIsANumberHasAPrecision() {
        #expect(!draft(["entity_id": "sensor.text"]).showsPrecision(attributes: [:]))
        #expect(draft(["entity_id": "sensor.text"]).showsPrecision(attributes: ["state_class": "measurement"]))
        #expect(draft(["entity_id": "sensor.text"]).showsPrecision(attributes: ["unit_of_measurement": "W"]))
        #expect(
            !draft(["entity_id": "sensor.when", "original_device_class": "timestamp"])
                .showsPrecision(attributes: [:])
        )
        #expect(!draft(["entity_id": "number.volume"]).showsPrecision(attributes: ["unit_of_measurement": "%"]))
        // A number has a unit to pick, and nothing else.
        let number = draft(["entity_id": "number.target", "original_device_class": "temperature"], unit: "°C")
        #expect(number.showsUnit(convertibleUnits: ["°C", "°F"]))
        var changed = number
        changed.unitOfMeasurement = "°F"
        #expect(changed.changes(from: number) == [
            "options_domain": "number", "options": ["unit_of_measurement": "°F"],
        ])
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
