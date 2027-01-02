import Foundation
@testable import Shared
import Testing

@Suite("State Precision Tests")
struct StatePrecisionTests {
    @Test("A raw state with three decimal places rounds before localization")
    func threeDecimalPlaces() {
        for locale in ["fi_FI", "de_DE", "en_US"] {
            let result = StatePrecision.adjustPrecision(
                stateValue: "8.916",
                decimalPlaces: 0,
                locale: Locale(identifier: locale)
            )

            #expect(result == "9")
        }
    }

    @Test("A raw integer uses the locale grouping separator")
    func groupedThousandsWithZeroDecimals() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "2448",
            decimalPlaces: 0,
            locale: Locale(identifier: "de_DE")
        )

        #expect(result == "2.448")
    }

    @Test("Given decimal state value and zero decimal places when adjusted then rounds with locale grouping")
    func decimalValueWithZeroDecimalsAndGrouping() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "2448.4",
            decimalPlaces: 0,
            locale: Locale(identifier: "en_US")
        )

        #expect(result == "2,448")
    }

    @Test("Given negative integer value when adjusted then keeps sign and locale thousands separator")
    func negativeIntegerWithGrouping() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "-7418",
            decimalPlaces: 0,
            locale: Locale(identifier: "en_US")
        )

        #expect(result == "-7,418")
    }

    @Test("A negative raw decimal rounds without treating the dot as grouping")
    func negativeDecimalWithThreePlaces() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "-7.418",
            decimalPlaces: 0,
            locale: Locale(identifier: "de_DE")
        )

        #expect(result == "-7")
    }

    @Test("Given signed grouped value with comma separator when adjusted then keeps full integer magnitude")
    func signedGroupedValueWithCommaSeparator() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "-7,418",
            decimalPlaces: 0,
            locale: Locale(identifier: "en_US")
        )

        #expect(result == "-7,418")
    }

    @Test("Given a unit-converted state with float noise when adjusted then rounds like the frontend")
    func floatNoiseRoundsToDisplayPrecision() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "78.99999999999999",
            decimalPlaces: 1,
            locale: Locale(identifier: "en_US")
        )

        #expect(result == "79.0")
    }

    @Test("Given a non-numeric state when adjusted then passes through unchanged")
    func nonNumericStatePassesThrough() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "unavailable",
            decimalPlaces: 1,
            locale: Locale(identifier: "en_US")
        )

        #expect(result == "unavailable")
    }

    @Test("Given comma decimal state value in locale when adjusted then keeps locale decimals without grouping")
    func localizedDecimalValue() {
        let result = StatePrecision.adjustPrecision(
            stateValue: "12,34",
            decimalPlaces: 1,
            locale: Locale(identifier: "de_DE")
        )

        #expect(result == "12,3")
    }
}
