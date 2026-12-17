import Foundation
import HAEntityDisplay
import Testing

/// Ports `test/common/entity/value_parts.test.ts`.
struct ValuePartsTests {
    private func part(_ type: ValuePartType, _ value: String) -> ValuePart {
        ValuePart(type: type, value: value)
    }

    @Test func valueKeepsSignAndDropsUnitWhenSymbolLeads() {
        let parts = [part(.value, "-"), part(.unit, "$"), part(.value, "12.00")]
        #expect(ValueParts.valueFromParts(parts) == "-12.00")
    }

    @Test func valueKeepsSignAndDropsUnitWhenSymbolTrails() {
        let parts = [part(.value, "-12,00"), part(.literal, " "), part(.unit, "€")]
        #expect(ValueParts.valueFromParts(parts) == "-12,00")
    }

    @Test func valueTrimsLiteralLeftBehindByLeadingUnit() {
        let parts = [part(.unit, "€"), part(.literal, " "), part(.value, "-12,00")]
        #expect(ValueParts.valueFromParts(parts) == "-12,00")
    }

    @Test func valueIsUnchangedWhenThereIsNoUnit() {
        #expect(ValueParts.valueFromParts([part(.value, "21")]) == "21")
    }

    @Test func unitReturnsTheUnitValue() {
        let parts = [part(.value, "21"), part(.literal, " "), part(.unit, "°C")]
        #expect(ValueParts.unitFromParts(parts) == "°C")
    }

    @Test func unitIsEmptyWhenThereIsNoUnit() {
        #expect(ValueParts.unitFromParts([part(.value, "21")]) == "")
    }

    @Test func positionIsBeforeWhenSymbolSitsBetweenSignAndDigits() {
        let parts = [part(.value, "-"), part(.unit, "$"), part(.value, "12.00")]
        #expect(ValueParts.unitPosition(parts) == .before)
    }

    @Test func positionIsBeforeWhenSymbolLeads() {
        let parts = [part(.unit, "€"), part(.literal, " "), part(.value, "-12,00")]
        #expect(ValueParts.unitPosition(parts) == .before)
    }

    @Test func positionIsAfterWhenSymbolTrails() {
        let parts = [part(.value, "-12,00"), part(.literal, " "), part(.unit, "€")]
        #expect(ValueParts.unitPosition(parts) == .after)
    }

    @Test func negativeMonetaryPartsKeepSignWithValueAndExposeSymbolAsUnit() {
        let localeData = FrontendLocale(
            language: "en",
            numberFormat: .commaDecimal,
            timeFormat: .amPm,
            dateFormat: .language,
            timeZone: .local,
            firstWeekday: .language
        )
        let stateObj = DisplayEntity(
            entityId: "sensor.balance",
            state: "-12",
            attributes: ["device_class": "monetary", "unit_of_measurement": "USD"]
        )
        let parts = StateDisplay.computeStateToParts(
            TestFixtures.echoLocalize,
            stateObj,
            localeData,
            TestFixtures.demoConfig,
            { _ in nil },
            host: .test
        )
        #expect(ValueParts.valueFromParts(parts) == "-12.00")
        #expect(ValueParts.unitFromParts(parts) == "$")
    }
}
