import Foundation
import HAEntityDisplay
import Testing

/// The values the app hands in: the user's locale as the server stores it, the server's units and
/// the translations.
struct InputsTests {
    @Test func localeFromTheServersUserData() {
        let locale = FrontendLocale(
            userData: [
                "language": "nl",
                "number_format": "decimal_comma",
                "time_format": "24",
                "date_format": "DMY",
                "time_zone": "server",
                "first_weekday": "monday",
            ],
            fallbackLanguage: "en"
        )
        #expect(locale == FrontendLocale(
            language: "nl",
            numberFormat: .decimalComma,
            timeFormat: .twentyFour,
            dateFormat: .dmy,
            timeZone: .server,
            firstWeekday: .monday
        ))
    }

    @Test func localeOfAUserWithNoStoredData() {
        let expected = FrontendLocale(
            language: "en-GB",
            numberFormat: .language,
            timeFormat: .language,
            dateFormat: .language,
            timeZone: .local,
            firstWeekday: .language
        )
        #expect(FrontendLocale(userData: nil, fallbackLanguage: "en-GB") == expected)
        #expect(FrontendLocale(userData: [:], fallbackLanguage: "en-GB") == expected)
        #expect(FrontendLocale(userData: ["language": ""], fallbackLanguage: "en-GB") == expected)
        #expect(FrontendLocale(language: "en-GB") == expected)
    }

    @Test func localeWithValuesThisPackageDoesNotKnow() {
        let locale = FrontendLocale(
            userData: [
                "language": "en",
                "number_format": "roman",
                "time_format": 24,
                "date_format": "YDM",
                "time_zone": "mars",
                "first_weekday": "someday",
            ],
            fallbackLanguage: "de"
        )
        #expect(locale.numberFormat == .unknown)
        // A value of the wrong type is as good as none.
        #expect(locale.timeFormat == .language)
        #expect(locale.dateFormat == .unknown)
        #expect(locale.timeZone == .unknown)
        #expect(locale.firstWeekday == .unknown)
    }

    @Test func unitSystem() {
        let unitSystem = ServerUnitSystem(units: ["length": "mi", "temperature": "°F", "wind_speed": "mph"])
        #expect(unitSystem[.length] == "mi")
        #expect(unitSystem[.temperature] == "°F")
        #expect(unitSystem[.windSpeed] == "mph")
        #expect(unitSystem[.pressure] == nil)
        #expect(unitSystem[measureNamed: "wind_speed"] == "mph")
        #expect(ServerUnitSystem(temperature: "°C")[.temperature] == "°C")
    }

    @Test func localizationTreatsAnEmptyTranslationAsNone() {
        let localization = FrontendLocalization(
            backend: { ["a": "A", "empty": ""][$0] },
            frontend: { $0 == .stateDefaultUnknown ? "Onbekend" : ($0 == .updatePreparing ? "" : nil) }
        )
        #expect(localization.localize("a") == "A")
        #expect(localization.localize("empty") == nil)
        #expect(localization.localize("missing") == nil)
        #expect(localization.string(.stateDefaultUnknown) == "Onbekend")
        #expect(localization.string(.stateDefaultUnavailable) == "Unavailable")
        #expect(localization.string(.updatePreparing) == "Preparing")
    }

    @Test func backendTranslationKeys() {
        #expect(
            BackendTranslationKey.entityState(
                platform: "demo",
                domain: "select",
                translationKey: "speed",
                state: "fast"
            ) ==
                "component.demo.entity.select.speed.state.fast"
        )
        #expect(
            BackendTranslationKey.entityUnitOfMeasurement(
                platform: "demo",
                domain: "sensor",
                translationKey: "steps"
            ) ==
                "component.demo.entity.sensor.steps.unit_of_measurement"
        )
        #expect(
            BackendTranslationKey.entityAttributeState(
                platform: "demo",
                domain: "light",
                translationKey: "lamp",
                attribute: "effect",
                value: "candle"
            ) == "component.demo.entity.light.lamp.state_attributes.effect.state.candle"
        )
        #expect(
            BackendTranslationKey.entityAttributeName(
                platform: "demo",
                domain: "light",
                translationKey: "lamp",
                attribute: "effect"
            ) == "component.demo.entity.light.lamp.state_attributes.effect.name"
        )
        #expect(
            BackendTranslationKey.componentState(domain: "binary_sensor", deviceClass: "motion", state: "on") ==
                "component.binary_sensor.entity_component.motion.state.on"
        )
        #expect(
            BackendTranslationKey.componentState(domain: "light", state: "on") ==
                "component.light.entity_component._.state.on"
        )
        #expect(
            BackendTranslationKey.componentName(domain: "sensor", deviceClass: "temperature") ==
                "component.sensor.entity_component.temperature.name"
        )
        #expect(
            BackendTranslationKey.componentAttributeState(
                domain: "climate",
                attribute: "hvac_action",
                value: "heating"
            ) ==
                "component.climate.entity_component._.state_attributes.hvac_action.state.heating"
        )
        #expect(
            BackendTranslationKey.componentAttributeName(
                domain: "climate",
                deviceClass: "x",
                attribute: "hvac_action"
            ) ==
                "component.climate.entity_component.x.state_attributes.hvac_action.name"
        )
        // A registry entry without a platform reads "undefined", as in the frontend's template.
        #expect(
            BackendTranslationKey.entityState(
                platform: nil,
                domain: "select",
                translationKey: "speed",
                state: "fast"
            ) ==
                "component.undefined.entity.select.speed.state.fast"
        )
    }
}
