import Foundation
import HAEntityDisplay
import Testing

/// Entities as a live dashboard has them, for an English user who left every format at "follow my
/// language". The expected text is what the web frontend shows.
struct LiveDashboardCasesTests {
    private let formatter = EntityDisplayFormatter.english()

    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) -> DisplayEntity {
        DisplayEntity(entityId: entityId, state: state, attributes: attributes)
    }

    // MARK: - Numbers

    @Test func inputNumberHasNoDecimalsItWasNotGiven() {
        let attributes: [String: Any] = ["min": 0, "max": 100, "step": 1, "mode": "slider"]
        #expect(formatter.stateDisplay(entity("input_number.volume", "42", attributes)) == "42")
        // The server writes the state as a float, and a whole step makes it an integer again.
        #expect(formatter.stateDisplay(entity("input_number.volume", "42.0", attributes)) == "42")
    }

    @Test func temperatureSensorKeepsItsDecimalAndHasANoBreakSpaceBeforeItsUnit() {
        let sensor = entity("sensor.outside_temperature", "15.6", [
            "unit_of_measurement": "°C",
            "device_class": "temperature",
            "state_class": "measurement",
        ])
        #expect(formatter.stateDisplay(sensor) == "15.6\u{00A0}°C")
        #expect(formatter.stateParts(sensor) == [
            ValuePart(type: .value, value: "15.6"),
            ValuePart(type: .literal, value: "\u{00A0}"),
            ValuePart(type: .unit, value: "°C"),
        ])
    }

    @Test func humiditySensorKeepsItsTrailingZeroAndHasNoSpaceBeforePercentInEnglish() {
        let sensor = entity("sensor.outside_humidity", "48.0", [
            "unit_of_measurement": "%",
            "device_class": "humidity",
        ])
        #expect(formatter.stateDisplay(sensor) == "48.0%")
    }

    @Test func percentHasASpaceInLanguagesThatWriteOne() {
        var german = formatter
        german.locale = FrontendLocale(language: "de")
        let sensor = entity("sensor.outside_humidity", "48.0", ["unit_of_measurement": "%"])
        #expect(german.stateDisplay(sensor) == "48,0\u{00A0}%")
    }

    @Test func pressureSensorIsGroupedAndKeepsItsTrailingZeros() {
        let sensor = entity("sensor.pressure", "1013.00", ["unit_of_measurement": "hPa"])
        #expect(formatter.stateDisplay(sensor) == "1,013.00\u{00A0}hPa")
    }

    @Test func energySensorKeepsItsZeros() {
        let sensor = entity("sensor.energy", "0.00", ["unit_of_measurement": "MWh", "state_class": "total"])
        #expect(formatter.stateDisplay(sensor) == "0.00\u{00A0}MWh")
    }

    @Test func displayPrecisionOfTheRegistryWins() {
        let formatter = EntityDisplayFormatter.english(entities: [
            "sensor.power": EntityRegistryDisplayEntry(displayPrecision: 1),
        ])
        let sensor = entity("sensor.power", "1234.5678", ["unit_of_measurement": "W"])
        #expect(formatter.stateDisplay(sensor) == "1,234.6\u{00A0}W")
    }

    @Test func negativeNumbersHaveAHyphenMinusInEnglish() {
        let sensor = entity("sensor.outside_temperature", "-3.5", ["unit_of_measurement": "°C"])
        #expect(formatter.stateDisplay(sensor) == "-3.5\u{00A0}°C")
        #expect(formatter.stateDisplay(sensor).unicodeScalars.first == "\u{002D}")
    }

    @Test(arguments: [
        (FrontendNumberFormat.language, "1,234,567.89"),
        (.commaDecimal, "1,234,567.89"),
        (.decimalComma, "1.234.567,89"),
        (.spaceComma, "1\u{202F}234\u{202F}567,89"),
        (.quoteDecimal, "1'234'567.89"),
        (.none, "1234567.89"),
        (.system, "1.234.567,89"),
        (.unknown, "1,234,567.89"),
    ])
    func numberFormatPreference(numberFormat: FrontendNumberFormat, expected: String) throws {
        let locale = FrontendLocale(language: "en", numberFormat: numberFormat)
        // The device is German, which only the system format follows.
        let host = HostEnvironment.test(now: Date(), locale: "de-DE")
        #expect(try NumberFormatting.formatNumber("1234567.89", locale, host: host) == expected)
    }

    // MARK: - Words

    @Test func binarySensorReadsItsDeviceClassTranslation() {
        #expect(formatter.stateDisplay(entity("binary_sensor.hall", "on", ["device_class": "motion"])) == "Detected")
    }

    @Test func binarySensorFallsBackToTheRawStateWithoutATranslation() {
        var untranslated = formatter
        untranslated.localization = TestFixtures.noLocalize
        #expect(untranslated.stateDisplay(entity("binary_sensor.hall", "on", ["device_class": "motion"])) == "on")
    }

    @Test func selectReadsTheTranslationOfItsIntegration() {
        let formatter = EntityDisplayFormatter.english(entities: [
            "select.speed": EntityRegistryDisplayEntry(translationKey: "speed", platform: "demo"),
        ])
        #expect(formatter.stateDisplay(entity("select.speed", "ridiculous_speed")) == "Ridiculous speed")
    }

    @Test func textIsNeverCapitalised() {
        #expect(formatter.stateDisplay(entity("text.greeting", "world")) == "world")
        #expect(formatter.stateContentText(entity("text.greeting", "world")) == "world")
    }

    @Test func unavailableAndUnknownAreTheFrontendsOwnWords() {
        #expect(
            formatter
                .stateDisplay(entity("sensor.gone", "unavailable", ["unit_of_measurement": "W"])) == "Unavailable"
        )
        #expect(formatter.stateDisplay(entity("light.gone", "unknown")) == "Unknown")
    }

    // MARK: - Dates and times

    @Test func dateEntityReadsAsALongDate() {
        #expect(formatter.stateDisplay(entity("date.birthday", "2020-01-01")) == "January 1, 2020")
    }

    @Test func timeEntityReadsOnTheUsersClock() {
        #expect(formatter.stateDisplay(entity("time.alarm", "12:00:00")) == "12:00 PM")
    }

    /// A date and a time entity have no time zone: they read the same wherever the device and the
    /// server are.
    @Test(arguments: ["Pacific/Auckland", "America/Los_Angeles", "UTC"])
    func dateAndTimeEntitiesDoNotMoveWithTheTimeZone(timeZone: String) {
        var formatter = formatter
        formatter.host = .test(now: TestFixtures.date(iso: "2026-12-16T23:30:00+00:00"), timeZone: timeZone)
        formatter.locale.timeZone = .server
        #expect(formatter.stateDisplay(entity("date.birthday", "2020-01-01")) == "January 1, 2020")
        #expect(formatter.stateDisplay(entity("time.alarm", "12:00:00")) == "12:00 PM")
        #expect(
            formatter.stateDisplay(entity("input_datetime.wake", "2020-01-01 07:30:00")) ==
                "January 1, 2020 at 7:30 AM"
        )
    }

    /// `compute_state_display` writes a datetime entity as a full date and time. It is the
    /// `state-display` element that turns the state of a timestamp domain into a relative time,
    /// which is what a tile shows.
    @Test func datetimeEntityReadsAsRelativeTimeOnATile() {
        let datetime = entity("datetime.last_service", "2020-01-01T12:00:00+00:00")
        #expect(formatter.stateDisplay(datetime) == "January 1, 2020 at 12:00 PM")
        #expect(formatter.stateContentText(datetime) == "6 years ago")
        #expect(formatter.stateContent(datetime) == [
            .timestamp(StateContentTimestamp(
                date: TestFixtures.date(iso: "2020-01-01T12:00:00+00:00"),
                format: .relative,
                capitalize: true
            )),
        ])
    }

    // MARK: - Default tile content

    @Test(arguments: [
        ("open", 100, "Open · 100%"),
        ("open", 70, "Open · 70%"),
        ("closed", 0, "Closed"),
    ])
    func coverShowsItsPositionUnlessItIsZero(state: String, position: Int, expected: String) {
        let cover = entity("cover.garage", state, ["current_position": position])
        #expect(formatter.stateContentText(cover) == expected)
    }

    @Test func coverWithoutAPositionShowsItsState() {
        #expect(formatter.stateContentText(entity("cover.garage", "open")) == "Open")
    }

    @Test func lightShowsItsBrightnessAsAPercentage() {
        #expect(formatter.stateContentText(entity("light.kitchen", "on", ["brightness": 181])) == "71%")
        #expect(formatter.stateContentText(entity("light.kitchen", "on", ["brightness": 255])) == "100%")
    }

    @Test func lightWithoutBrightnessShowsItsState() {
        #expect(formatter.stateContentText(entity("light.kitchen", "off", ["brightness": NSNull()])) == "Off")
        #expect(formatter.stateContentText(entity("light.kitchen", "on")) == "On")
        #expect(formatter.stateContentText(entity("light.kitchen", "on", ["brightness": 0])) == "On")
    }

    @Test func climateShowsItsStateAndCurrentTemperature() {
        let climate = entity("climate.living_room", "heat", ["current_temperature": 25, "temperature": 21])
        #expect(formatter.stateContentText(climate) == "Heat · 25\u{00A0}°C")
        #expect(formatter.stateContentText(entity("climate.living_room", "heat")) == "Heat")
    }

    @Test func fanShowsItsSpeedUnlessItIsZero() {
        #expect(formatter.stateContentText(entity("fan.bedroom", "on", ["percentage": 33])) == "33%")
        #expect(formatter.stateContentText(entity("fan.bedroom", "off", ["percentage": 0])) == "Off")
    }

    @Test func humidifierShowsItsStateAndCurrentHumidity() {
        let humidifier = entity("humidifier.bedroom", "on", ["current_humidity": 45, "humidity": 50])
        #expect(formatter.stateContentText(humidifier) == "On · 45%")
    }

    @Test func valveShowsItsPositionUnlessItIsZero() {
        #expect(formatter.stateContentText(entity("valve.garden", "open", ["current_position": 50])) == "Open · 50%")
        #expect(formatter.stateContentText(entity("valve.garden", "closed", ["current_position": 0])) == "Closed")
    }
}
