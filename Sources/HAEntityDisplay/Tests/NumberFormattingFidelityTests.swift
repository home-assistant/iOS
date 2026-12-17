import Foundation
import HAEntityDisplay
import Testing

/// Number formatting beyond the frontend's own tests, with the text a browser's `Intl.NumberFormat`
/// writes for the same input.
struct NumberFormattingFidelityTests {
    private let host = HostEnvironment.test
    private let english = FrontendLocale(language: "en")

    @Test func numberFormatToLocale() {
        func locales(_ numberFormat: FrontendNumberFormat) -> [String]? {
            NumberFormatting.numberFormatToLocale(FrontendLocale(language: "nl", numberFormat: numberFormat))
        }
        #expect(locales(.commaDecimal) == ["en-US", "en"])
        #expect(locales(.decimalComma) == ["de", "es", "it"])
        #expect(locales(.spaceComma) == ["fr", "sv", "cs"])
        #expect(locales(.quoteDecimal) == ["de-CH"])
        #expect(locales(.system) == nil)
        #expect(locales(.language) == ["nl"])
        #expect(locales(.none) == ["nl"])
        #expect(locales(.unknown) == ["nl"])
    }

    @Test func isNumericFromAttributes() {
        #expect(NumberFormatting.isNumericFromAttributes(["unit_of_measurement": "W"]))
        #expect(NumberFormatting.isNumericFromAttributes(["state_class": "measurement"]))
        #expect(!NumberFormatting.isNumericFromAttributes(["unit_of_measurement": ""]))
        #expect(!NumberFormatting.isNumericFromAttributes(["unit_of_measurement": NSNull()]))
        #expect(!NumberFormatting.isNumericFromAttributes(["device_class": "temperature"]))
        #expect(!NumberFormatting.isNumericFromAttributes([:]))
    }

    /// `Intl.NumberFormat` rounds halves away from zero.
    @Test(arguments: [
        (1.005, "1.01"),
        (2.675, "2.68"),
        (0.125, "0.13"),
        (-0.125, "-0.13"),
        (2.5, "2.5"),
        (1234.5678, "1,234.57"),
    ])
    func roundsHalvesAwayFromZero(number: Double, expected: String) throws {
        #expect(try NumberFormatting.formatNumber(.number(number), english, host: host) == expected)
    }

    @Test(arguments: [
        ("en", "-1,234.5"),
        ("de", "-1.234,5"),
        // French groups with a narrow no-break space.
        ("fr", "-1\u{202F}234,5"),
        // Swedish has a real minus sign and a no-break space.
        ("sv", "\u{2212}1\u{00A0}234,5"),
        // Spanish and Polish only group from five digits on.
        ("es", "-1234,5"),
        ("nl", "-1.234,5"),
    ])
    func signsAndSeparatorsOfTheLanguage(language: String, expected: String) throws {
        #expect(try NumberFormatting.formatNumber(-1234.5, FrontendLocale(language: language), host: host) == expected)
    }

    @Test func stringsThatAreNotNumbersComeBackAsTheyAre() throws {
        #expect(try NumberFormatting.formatNumber("abc", english, host: host) == "abc")
        #expect(try NumberFormatting.formatNumber("1,5", english, host: host) == "1,5")
        #expect(
            try NumberFormatting.formatNumberToParts("abc", english, host: host) ==
                [NumberPart(type: .literal, value: "abc")]
        )
    }

    @Test func specialNumbers() throws {
        #expect(try NumberFormatting.formatNumber(.number(.infinity), english, host: host) == "∞")
        #expect(try NumberFormatting.formatNumber(.number(.nan), english, host: host) == "NaN")
        #expect(try NumberFormatting.formatNumber("1e3", english, host: host) == "1,000")
        #expect(try NumberFormatting.formatNumber("  12  ", english, host: host) == "12")
    }

    @Test func formatNumberToParts() throws {
        #expect(try NumberFormatting.formatNumberToParts(-1234.5, english, host: host) == [
            NumberPart(type: .minusSign, value: "-"),
            NumberPart(type: .integer, value: "1"),
            NumberPart(type: .group, value: ","),
            NumberPart(type: .integer, value: "234"),
            NumberPart(type: .decimal, value: "."),
            NumberPart(type: .fraction, value: "5"),
        ])
    }

    @Test func currencyParts() throws {
        let dollars = NumberFormatOptions(style: .currency, currency: "USD", minimumFractionDigits: 2)
        #expect(try NumberFormatting.formatNumberToParts("-12.95", english, dollars, host: host) == [
            NumberPart(type: .minusSign, value: "-"),
            NumberPart(type: .currency, value: "$"),
            NumberPart(type: .integer, value: "12"),
            NumberPart(type: .decimal, value: "."),
            NumberPart(type: .fraction, value: "95"),
        ])
        let euros = NumberFormatOptions(style: .currency, currency: "EUR", minimumFractionDigits: 2)
        #expect(
            try NumberFormatting.formatNumber("-1234.5", FrontendLocale(language: "de"), euros, host: host) ==
                "-1.234,50\u{00A0}€"
        )
        #expect(try NumberFormatting.formatNumber(
            12,
            english,
            NumberFormatOptions(style: .currency, currency: "eur"),
            host: host
        ) == "€12.00")
        #expect(try NumberFormatting.formatNumber(
            12,
            english,
            NumberFormatOptions(style: .currency, currency: "JPY", maximumFractionDigits: 0),
            host: host
        ) == "¥12")
    }

    @Test func optionsIntlRefuses() {
        #expect(throws: NumberFormatError.minimumFractionDigitsAboveMaximum(minimum: 5, maximum: 2)) {
            try NumberFormatting.formatNumber(1, english, NumberFormatOptions(minimumFractionDigits: 5), host: host)
        }
        #expect(throws: NumberFormatError.fractionDigitsOutOfRange(101)) {
            try NumberFormatting.formatNumber(1, english, NumberFormatOptions(maximumFractionDigits: 101), host: host)
        }
        #expect(throws: NumberFormatError.fractionDigitsOutOfRange(-1)) {
            try NumberFormatting.formatNumber(1, english, NumberFormatOptions(minimumFractionDigits: -1), host: host)
        }
        #expect(throws: NumberFormatError.invalidCurrency("€")) {
            try NumberFormatting.formatNumber(
                1,
                english,
                NumberFormatOptions(style: .currency, currency: "€"),
                host: host
            )
        }
        #expect(throws: NumberFormatError.missingCurrency) {
            try NumberFormatting.formatNumber(1, english, NumberFormatOptions(style: .currency), host: host)
        }
    }

    @Test func formatNumberWithUnit() throws {
        #expect(try NumberFormatting.formatNumberWithUnit("21.5", "°C", english, host: host) == "21.5\u{00A0}°C")
        #expect(try NumberFormatting.formatNumberWithUnit(50, "%", english, host: host) == "50%")
        #expect(
            try NumberFormatting
                .formatNumberWithUnit(50, "%", FrontendLocale(language: "fr"), host: host) == "50\u{00A0}%"
        )
        #expect(try NumberFormatting.formatNumberWithUnit(90, "°", english, host: host) == "90°")
        #expect(try NumberFormatting.formatNumberWithUnit(90, "", english, host: host) == "90")
        #expect(try NumberFormatting.formatNumberWithUnit(90, nil, english, host: host) == "90")
    }

    @Test func unitSpacing() {
        #expect(UnitSpacing.blankBeforeUnit("°", english) == "")
        #expect(UnitSpacing.blankBeforeUnit("%", english) == "")
        #expect(UnitSpacing.blankBeforeUnit("%", nil) == "\u{00A0}")
        #expect(UnitSpacing.blankBeforeUnit("W", english) == "\u{00A0}")
        #expect(UnitSpacing.blankBeforeUnit("°C", english) == "\u{00A0}")
        for language in ["cs", "de", "fi", "fr", "sk", "sv"] {
            #expect(UnitSpacing.blankBeforePercent(FrontendLocale(language: language)) == "\u{00A0}")
        }
        for language in ["en", "nl", "es", "de-CH", "pt-BR"] {
            #expect(UnitSpacing.blankBeforePercent(FrontendLocale(language: language)) == "")
        }
    }

    // MARK: - States

    private func state(
        _ entityId: String,
        _ state: String,
        _ attributes: [String: Any],
        entry: EntityRegistryDisplayEntry? = nil,
        locale: FrontendLocale? = nil
    ) -> String {
        StateDisplay.computeStateDisplayFromEntityAttributes(
            TestFixtures.noLocalize,
            locale ?? english,
            TestFixtures.demoConfig,
            entry,
            entityId,
            attributes,
            state,
            host: host
        )
    }

    @Test func monetaryStates() {
        let euros: [String: Any] = ["device_class": "monetary", "unit_of_measurement": "EUR"]
        #expect(state("sensor.balance", "1234.5", euros) == "€1,234.50")
        let german = FrontendLocale(language: "de")
        #expect(state("sensor.balance", "1234.5", euros, locale: german) == "1.234,50\u{00A0}€")
        #expect(
            state("sensor.balance", "12.345", euros, entry: EntityRegistryDisplayEntry(displayPrecision: 0)) ==
                "€12"
        )
        // A unit that is not a currency code is written as any unit.
        #expect(
            state("sensor.balance", "12.5", ["device_class": "monetary", "unit_of_measurement": "€"]) ==
                "12.5\u{00A0}€"
        )
        // So is an amount whose digits cannot be had: a whole step asks for none, money for two.
        #expect(
            state("number.budget", "12", ["device_class": "monetary", "unit_of_measurement": "EUR", "step": 1]) ==
                "12\u{00A0}EUR"
        )
    }

    @Test func durationStates() {
        func duration(_ value: String, _ unit: String, precision: Int? = nil) -> String {
            state(
                "sensor.runtime",
                value,
                ["device_class": "duration", "unit_of_measurement": unit],
                entry: precision.map { EntityRegistryDisplayEntry(displayPrecision: $0) }
            )
        }
        #expect(duration("1.5", "h") == "1h 30m")
        #expect(duration("0.25", "min") == "0m 15s")
        #expect(duration("2", "d") == "2d")
        #expect(duration("1.999", "h", precision: 0) == "2h")
        // A negative fraction cannot be put in words, and neither can something that is no number.
        #expect(duration("-0.5", "h") == "-0.5\u{00A0}h")
        #expect(duration("12", "s") == "12\u{00A0}s")
        #expect(duration("abc", "h") == "abc\u{00A0}h")
    }

    @Test func numericSensorDeviceClassMakesAStateANumberWithoutAUnit() {
        #expect(state("sensor.air", "1234", ["device_class": "aqi"]) == "1,234")
        // The same state on anything but a sensor is words.
        #expect(state("binary_sensor.air", "1234", ["device_class": "aqi"]) == "1234")
    }

    @Test func displayPrecisionTheBrowserWouldRefuseShowsTheStateAsItIs() {
        let entry = EntityRegistryDisplayEntry(displayPrecision: 200)
        #expect(state("sensor.power", "12.5", ["unit_of_measurement": "W"], entry: entry) == "12.5\u{00A0}W")
    }
}
