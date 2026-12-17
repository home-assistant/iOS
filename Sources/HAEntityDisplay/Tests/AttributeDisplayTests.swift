import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/entity/compute_attribute_display.test.ts`.
struct AttributeDisplayTests {
    private let localizeMock = TestFixtures.localize([
        "component.test_platform.entity.sensor.test_translation_key.state_attributes.attribute.state.42": "42",
        "component.test_platform.entity.sensor.test_translation_key.state_attributes.attribute.state.attributeValue":
            "Localized Attribute Name",
        "component.media_player.entity_component.media_player.state_attributes.attribute.state.attributeValue":
            "Localized Media Player Attribute Name",
        "component.media_player.entity_component._.state_attributes.attribute.state.attributeValue":
            "Media Player Attribute Name",
    ])
    private let stateObjMock = DisplayEntity(
        entityId: "sensor.test",
        state: "",
        attributes: ["device_class": "temperature"]
    )
    private let localeMock = TestFixtures.languageOnlyLocale("en")
    private let configMock = ServerConfiguration(timeZone: "", unitSystem: ServerUnitSystem(temperature: "°C"))
    private let entitiesMock = [
        "sensor.test": EntityRegistryDisplayEntry(translationKey: "test_translation_key", platform: "test_platform"),
        "media_player.test": EntityRegistryDisplayEntry(platform: "media_player"),
    ]
    private let host = HostEnvironment.test

    private func value(
        _ stateObj: DisplayEntity? = nil,
        _ attribute: String,
        _ value: Any? = nil,
        localize: FrontendLocalization? = nil,
        locale: FrontendLocale? = nil,
        config: ServerConfiguration? = nil,
        entities: [String: EntityRegistryDisplayEntry]? = nil
    ) -> String {
        let entities = entities ?? entitiesMock
        return AttributeDisplay.computeAttributeValueDisplay(
            localize ?? localizeMock,
            stateObj ?? stateObjMock,
            locale ?? localeMock,
            config ?? configMock,
            { entities[$0] },
            attribute,
            value,
            host: host
        )
    }

    @Test func returnsUnknownStateForNullValue() {
        #expect(value(nil, "attribute", NSNull()) == "Unknown")
    }

    @Test func returnsFormattedNumberForNumericValue() {
        #expect(value(nil, "attribute", 42) == "42")
    }

    @Test func returnsNumberFromFormatter() {
        let stateObj = DisplayEntity(
            entityId: "media_player.test",
            state: "",
            attributes: ["device_class": "media_player", "volume_level": 0.42]
        )
        #expect(value(stateObj, "volume_level") == "42%")
    }

    @Test func returnsFormattedDateForDateString() {
        #expect(value(nil, "attribute", "2023-10-10") == "October 10, 2023")
    }

    @Test func doesNotShiftDateStringToAnotherDayInServerTimeZone() {
        var locale = localeMock
        locale.timeZone = .server
        var config = configMock
        config.timeZone = "America/New_York"
        #expect(value(nil, "attribute", "2023-10-10", locale: locale, config: config) == "October 10, 2023")
    }

    @Test func returnsFormattedDatetimeForTimestamp() {
        #expect(value(nil, "attribute", "2023-10-10T10:10:10") == "October 10, 2023 at 10:10:10")
    }

    @Test func returnsJSONStringForObjectValue() {
        #expect(value(nil, "attribute", ["key": "value"]) == #"{"key":"value"}"#)
    }

    @Test func returnsConcatenatedValuesForArray() {
        #expect(value(nil, "attribute", [1, 2, 3]) == "1, 2, 3")
    }

    @Test func setsSpecialUnitForWeatherDomain() {
        let stateObj = DisplayEntity(entityId: "weather.test", state: "", attributes: ["temperature": 42])
        #expect(value(stateObj, "temperature") == "42\u{00A0}°C")
    }

    @Test func setsTemperatureUnitForTemperatureAttribute() {
        let stateObj = DisplayEntity(entityId: "sensor.test", state: "", attributes: ["temperature": 42])
        #expect(value(stateObj, "temperature") == "42\u{00A0}°C")
    }

    @Test func returnsTranslationFromTranslationKey() {
        #expect(value(nil, "attribute", "attributeValue") == "Localized Attribute Name")
    }

    @Test func returnsDeviceClassTranslation() {
        let stateObj = DisplayEntity(
            entityId: "media_player.test",
            state: "",
            attributes: ["device_class": "media_player", "volume_level": 0.42]
        )
        #expect(value(stateObj, "attribute", "attributeValue") == "Localized Media Player Attribute Name")
    }

    @Test func returnsAttributeValueTranslation() {
        let stateObj = DisplayEntity(entityId: "media_player.test", state: "", attributes: ["volume_level": 0.42])
        #expect(value(stateObj, "attribute", "attributeValue") == "Media Player Attribute Name")
    }

    @Test func returnsTranslationOfGroupMember() {
        let localize = TestFixtures.localize([
            "component.member_platform.entity.light.member_key.state_attributes.effect.state.candle": "Candle",
            "component.switch_platform.entity.switch.switch_key.state_attributes.effect.state.candle":
                "Switch candle",
        ])
        let entities = [
            "light.group": EntityRegistryDisplayEntry(platform: "group"),
            "light.plain": EntityRegistryDisplayEntry(platform: "plain_platform"),
            "switch.member": EntityRegistryDisplayEntry(translationKey: "switch_key", platform: "switch_platform"),
            "light.member": EntityRegistryDisplayEntry(translationKey: "member_key", platform: "member_platform"),
        ]
        let stateObj = DisplayEntity(
            entityId: "light.group",
            state: "",
            attributes: ["entity_id": ["light.plain", "switch.member", "light.member"]]
        )

        #expect(value(stateObj, "effect", "candle", localize: localize, entities: entities) == "Candle")
        #expect(value(stateObj, "effect", "fire", localize: localize, entities: entities) == "fire")
    }

    @Test func returnsTranslationOfMemberInGroupEntities() {
        let localize = TestFixtures.localize([
            "component.member_platform.entity.light.member_key.state_attributes.effect.state.candle": "Candle",
        ])
        let entities = [
            "light.integration_group": EntityRegistryDisplayEntry(platform: "integration_platform"),
            "light.member": EntityRegistryDisplayEntry(translationKey: "member_key", platform: "member_platform"),
        ]
        let stateObj = DisplayEntity(
            entityId: "light.integration_group",
            state: "",
            attributes: ["group_entities": ["light.member"]]
        )

        #expect(value(stateObj, "effect", "candle", localize: localize, entities: entities) == "Candle")
    }

    @Test func returnsAttributeValue() {
        let stateObj = DisplayEntity(entityId: "media_player.test", state: "", attributes: ["volume_level": 0.42])
        #expect(value(stateObj, "attribute", "attributeValue2") == "attributeValue2")
    }

    // MARK: - computeAttributeNameDisplay

    private func name(
        _ stateObj: DisplayEntity,
        _ attribute: String,
        localize: FrontendLocalization,
        entities: [String: EntityRegistryDisplayEntry] = [:]
    ) -> String {
        AttributeDisplay.computeAttributeNameDisplay(localize, stateObj, { entities[$0] }, attribute)
    }

    /// The frontend's mocks that know one key and answer "unknown" for every other.
    private func onlyKnowing(_ key: String, as translation: String) -> FrontendLocalization {
        FrontendLocalization(backend: { $0 == key ? translation : "unknown" })
    }

    @Test func returnsLocalizedNameForAttribute() {
        let localize = onlyKnowing(
            "component.light.entity.light.entity_translation_key.state_attributes.updated_at.name",
            as: "Updated at"
        )
        let stateObj = DisplayEntity(entityId: "light.test", state: "", attributes: ["device_class": "light"])
        let entities = [
            "light.test": EntityRegistryDisplayEntry(translationKey: "entity_translation_key", platform: "light"),
        ]
        #expect(name(stateObj, "updated_at", localize: localize, entities: entities) == "Updated at")
    }

    @Test func returnsDeviceClassTranslationForName() {
        // The frontend's mock answers "unknown" for any other key, but the entity has no
        // translation key, so the device class key is the first one asked for.
        let localize = onlyKnowing(
            "component.light.entity_component.light.state_attributes.brightness.name",
            as: "Brightness"
        )
        let stateObj = DisplayEntity(entityId: "light.test", state: "", attributes: ["device_class": "light"])
        #expect(name(stateObj, "brightness", localize: localize) == "Brightness")
    }

    @Test func returnsDefaultAttributeName() {
        let localize = onlyKnowing(
            "component.light.entity_component._.state_attributes.brightness.name",
            as: "Brightness"
        )
        let stateObj = DisplayEntity(entityId: "light.test", state: "")
        #expect(name(stateObj, "brightness", localize: localize) == "Brightness")
    }

    @Test func returnsCapitalizedAttributeName() {
        let localize = FrontendLocalization(backend: { _ in "" }, frontend: { _ in "" })
        let stateObj = DisplayEntity(entityId: "light.test", state: "")
        #expect(
            name(stateObj, "brightness__ip_id_mac_gps_GPS", localize: localize) == "Brightness  IP ID MAC GPS GPS"
        )
    }

    /// No integration translates the attributes every entity can have (#54691)
    @Test func translatesCommonAttributesFromTheFrontend() {
        let localize = FrontendLocalization(
            backend: { _ in "" },
            frontend: { $0 == .attributeNameFriendlyName ? "Friendly name (translated)" : "" }
        )
        let stateObj = DisplayEntity(entityId: "sensor.test", state: "")
        #expect(name(stateObj, "friendly_name", localize: localize) == "Friendly name (translated)")
    }
}
