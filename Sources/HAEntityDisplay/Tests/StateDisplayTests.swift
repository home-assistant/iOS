import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/entity/compute_state_display.test.ts`.
struct StateDisplayTests {
    private let localize = TestFixtures.echoLocalize
    private let config = TestFixtures.demoConfig
    private let host = HostEnvironment.test
    private var localeData = FrontendLocale(
        language: "en",
        numberFormat: .commaDecimal,
        timeFormat: .amPm,
        dateFormat: .language,
        timeZone: .local,
        firstWeekday: .language
    )

    private func display(
        _ entityId: String,
        _ state: String,
        _ attributes: [String: Any] = [:],
        localize: FrontendLocalization? = nil,
        entities: [String: EntityRegistryDisplayEntry] = [:],
        explicitState: String? = nil
    ) -> String {
        StateDisplay.computeStateDisplay(
            localize ?? self.localize,
            DisplayEntity(entityId: entityId, state: state, attributes: attributes),
            localeData,
            config,
            { entities[$0] },
            explicitState,
            host: host
        )
    }

    @Test func localizesBinarySensorDefaults() {
        #expect(display("binary_sensor.test", "off") == "component.binary_sensor.entity_component._.state.off")
    }

    @Test func localizesBinarySensorDeviceClass() {
        #expect(
            display("binary_sensor.test", "off", ["device_class": "moisture"]) ==
                "component.binary_sensor.entity_component.moisture.state.off"
        )
    }

    @Test func localizesBinarySensorInvalidDeviceClass() {
        let altLocalize = FrontendLocalization(
            backend: { $0 == "state.binary_sensor.invalid_device_class.off" ? "" : $0 },
            frontend: { $0.rawValue }
        )
        #expect(
            display("binary_sensor.test", "off", ["device_class": "invalid_device_class"], localize: altLocalize) ==
                "component.binary_sensor.entity_component.invalid_device_class.state.off"
        )
    }

    @Test func localizesSensorValueWithUnits() {
        #expect(display("sensor.test", "123", ["unit_of_measurement": "m"]) == "123\u{00A0}m")
    }

    @Test func localizesNumericSensorValueWithTranslatedUnitOfMeasurement() {
        let entities = [
            "sensor.test": EntityRegistryDisplayEntry(
                translationKey: "custom_translation",
                platform: "custom_integration"
            ),
        ]
        #expect(
            display("sensor.test", "1234", ["state_class": "measurement"], entities: entities) ==
                "1,234\u{00A0}component.custom_integration.entity.sensor.custom_translation.unit_of_measurement"
        )
    }

    @Test func localizesAndFormatsNumericSensorValueWithUnits() {
        #expect(display("sensor.test", "1234.5", ["unit_of_measurement": "m"]) == "1,234.5\u{00A0}m")
    }

    @Test func localizesAndFormatsNumericSensorValueWithStateClass() {
        #expect(display("sensor.test", "1234.5", ["state_class": "measurement"]) == "1,234.5")
    }

    @Test func localizesUnknownSensorValueWithUnits() {
        #expect(display("sensor.test", "unknown", ["unit_of_measurement": "m"]) == "state.default.unknown")
    }

    @Test func localizesUnavailableSensorValueWithUnits() {
        #expect(display("sensor.test", "unavailable", ["unit_of_measurement": "m"]) == "state.default.unavailable")
    }

    @Test func localizesSensorValueWithComponentTranslation() {
        let key = "component.sensor.entity_component._.state.custom_state"
        let altLocalize = FrontendLocalization(backend: { $0 == key ? $0 : "" }, frontend: { $0.rawValue })
        #expect(display("sensor.test", "custom_state", localize: altLocalize) == key)
    }

    @Test(arguments: ["counter", "number", "input_number"])
    func localizesNumberEntityValueWithTranslatedUnitOfMeasurement(domain: String) {
        let entityId = "\(domain).test"
        let entities = [
            entityId: EntityRegistryDisplayEntry(translationKey: "custom_translation", platform: "custom_integration"),
        ]
        #expect(
            display(entityId, "1234", entities: entities) ==
                "1,234\u{00A0}component.custom_integration.entity.\(domain).custom_translation.unit_of_measurement"
        )
    }

    private let fullDateTimeAttributes: [String: Any] = [
        "has_date": true,
        "has_time": true,
        "year": 2017,
        "month": 11,
        "day": 18,
        "hour": 23,
        "minute": 12,
        "second": 13,
    ]

    @Test mutating func localizesInputDatetimeWithFullDateTime() {
        #expect(
            display("input_datetime.test", "2017-11-18 23:12:00", fullDateTimeAttributes) ==
                "November 18, 2017 at 11:12 PM"
        )
        localeData.timeFormat = .twentyFour
        #expect(
            display("input_datetime.test", "2017-11-18 23:12:00", fullDateTimeAttributes) ==
                "November 18, 2017 at 23:12"
        )
    }

    @Test func localizesInputDatetimeWithDate() {
        var attributes = fullDateTimeAttributes
        attributes["has_time"] = false
        #expect(display("input_datetime.test", "2017-11-18", attributes) == "November 18, 2017")
    }

    @Test mutating func localizesInputDatetimeWithTime() {
        var attributes = fullDateTimeAttributes
        attributes["has_date"] = false
        localeData.timeFormat = .amPm
        #expect(display("input_datetime.test", "23:12:00", attributes) == "11:12 PM")
        localeData.timeFormat = .twentyFour
        #expect(display("input_datetime.test", "23:12:00", attributes) == "23:12")
    }

    @Test mutating func localizesInputDatetimeStateParameterWithFullDateTime() {
        #expect(
            display("input_datetime.test", "123", fullDateTimeAttributes, explicitState: "2021-07-04 15:40:03") ==
                "July 4, 2021 at 3:40 PM"
        )
        localeData.timeFormat = .twentyFour
        #expect(
            display("input_datetime.test", "123", fullDateTimeAttributes, explicitState: "2021-07-04 15:40:03") ==
                "July 4, 2021 at 15:40"
        )
    }

    @Test func localizesInputDatetimeStateParameterWithDate() {
        #expect(
            display("input_datetime.test", "123", fullDateTimeAttributes, explicitState: "2021-07-04") ==
                "July 4, 2021"
        )
    }

    @Test mutating func localizesInputDatetimeStateParameterWithTime() {
        localeData.timeFormat = .amPm
        #expect(
            display("input_datetime.test", "123", fullDateTimeAttributes, explicitState: "17:05:07") == "5:05 PM"
        )
        localeData.timeFormat = .twentyFour
        #expect(
            display("input_datetime.test", "123", fullDateTimeAttributes, explicitState: "17:05:07") == "17:05"
        )
    }

    @Test func localizesUnavailable() {
        #expect(display("sensor.test", "unavailable") == "state.default.unavailable")
    }

    @Test func localizesCustomState() {
        // No matches can be found
        let altLocalize = FrontendLocalization(backend: { _ in "" }, frontend: { _ in "" })
        #expect(display("sensor.test", "My Custom State", localize: altLocalize) == "My Custom State")
    }

    @Test func localizesUsingTranslationKey() {
        let entities = [
            "sensor.test": EntityRegistryDisplayEntry(
                translationKey: "custom_translation",
                platform: "custom_integration"
            ),
        ]
        #expect(
            display("sensor.test", "custom_state", entities: entities) ==
                "component.custom_integration.entity.sensor.custom_translation.state.custom_state"
        )
    }

    // MARK: - computeStateDisplayFromEntityAttributes with numeric device classes

    private func displayFromAttributes(
        _ entityId: String,
        _ attributes: [String: Any],
        _ state: String,
        entity: EntityRegistryDisplayEntry? = nil
    ) -> String {
        StateDisplay.computeStateDisplayFromEntityAttributes(
            TestFixtures.noLocalize,
            TestFixtures.languageOnlyLocale("en"),
            ServerConfiguration(timeZone: ""),
            entity,
            entityId,
            attributes,
            state,
            host: host
        )
    }

    @Test func formatsDurationSensor() {
        let result = displayFromAttributes(
            "number.test",
            ["device_class": "duration", "unit_of_measurement": "min"],
            "12",
            entity: EntityRegistryDisplayEntry(displayPrecision: 2)
        )
        #expect(result == "12m")
    }

    @Test func formatsDurationSensorWithSeconds() {
        let result = displayFromAttributes(
            "number.test",
            ["device_class": "duration", "unit_of_measurement": "s"],
            "12"
        )
        #expect(result == "12\u{00A0}s")
    }

    @Test func formatsMonetaryDeviceClass() {
        let result = displayFromAttributes(
            "number.test",
            ["device_class": "monetary", "unit_of_measurement": "USD"],
            "12"
        )
        #expect(result == "$12.00")
    }

    @Test func formatsNegativeMonetaryDeviceClass() {
        let result = displayFromAttributes(
            "number.test",
            ["device_class": "monetary", "unit_of_measurement": "USD"],
            "-12"
        )
        // What `new Intl.NumberFormat("en", { style: "currency", currency: "USD" }).format(-12)` gives.
        #expect(result == "-$12.00")
    }

    @Test func splitsNegativeMonetaryValueIntoMultipleValueParts() {
        let parts = StateDisplay.computeStateToParts(
            TestFixtures.noLocalize,
            DisplayEntity(
                entityId: "sensor.balance",
                state: "-12.95",
                attributes: ["device_class": "monetary", "unit_of_measurement": "USD"]
            ),
            TestFixtures.languageOnlyLocale("en"),
            ServerConfiguration(timeZone: ""),
            { _ in nil },
            host: host
        )

        let valueParts = parts.filter { $0.type == .value }

        // The currency symbol splits the number, so the minus sign ends up in a
        // separate value part from the digits.
        #expect(valueParts.count > 1)
        #expect(valueParts.map(\.value).joined() == "-12.95")
    }

    // MARK: - computeStateDisplayFromEntityAttributes datetime device class

    @Test func formatsDatetimeSensor() {
        let result = displayFromAttributes("button.test", [:], "2020-01-01T12:00:00+00:00")
        #expect(result == "January 1, 2020 at 12:00")
    }
}
