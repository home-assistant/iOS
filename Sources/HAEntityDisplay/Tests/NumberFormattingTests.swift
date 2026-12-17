import Foundation
@testable import HAEntityDisplay
import Testing

/// Ports `test/common/string/format_number.test.ts`.
struct NumberFormattingTests {
    private let defaultLocale = FrontendLocale(language: "en")
    private var noneLocale: FrontendLocale { FrontendLocale(language: "en", numberFormat: FrontendNumberFormat.none) }
    private let host = HostEnvironment.test

    @Test func formatsEnglishNumbers() throws {
        #expect(try NumberFormatting.formatNumber(1234.5, defaultLocale, host: host) == "1,234.5")
    }

    @Test func formatNoneKeepsDotDespiteLanguageDe() throws {
        let locale = FrontendLocale(language: "de", numberFormat: FrontendNumberFormat.none)
        #expect(try NumberFormatting.formatNumber(1.23, locale, host: host) == "1.23")
    }

    @Test func zeroIsKeptForFormatLanguage() throws {
        #expect(try NumberFormatting.formatNumber(0, defaultLocale, host: host) == "0")
    }

    @Test func zeroIsKeptForFormatNone() throws {
        #expect(try NumberFormatting.formatNumber(0, noneLocale, host: host) == "0")
    }

    @Test func emptyStringInputForFormatNone() throws {
        #expect(try NumberFormatting.formatNumber("", noneLocale, host: host) == "")
    }

    @Test func emptyStringInputForFormatLanguage() throws {
        #expect(try NumberFormatting.formatNumber("", defaultLocale, host: host) == "0")
    }

    @Test func interleavedCallsWithDifferentOptionsStayConsistent() throws {
        for _ in 0 ..< 3 {
            #expect(try NumberFormatting.formatNumber(1234.5, defaultLocale, host: host) == "1,234.5")
            #expect(
                try NumberFormatting.formatNumber(
                    1234.5,
                    defaultLocale,
                    NumberFormatOptions(minimumFractionDigits: 2),
                    host: host
                ) == "1,234.50"
            )
            #expect(try NumberFormatting.formatNumber("1234.50", defaultLocale, host: host) == "1,234.50")
            #expect(try NumberFormatting.formatNumber(1234.5, noneLocale, host: host) == "1234.5")
        }
    }

    @Test func formatsNumberWithOptions() throws {
        let options = NumberFormatOptions(minimumFractionDigits: 2)
        #expect(try NumberFormatting.formatNumber(1234.5, defaultLocale, options, host: host) == "1,234.50")
    }

    @Test func formatsNumberWithFractionDigitsOptionsIfNumberFormatIsNone() throws {
        let options = NumberFormatOptions(minimumFractionDigits: 2, maximumFractionDigits: 2)
        #expect(try NumberFormatting.formatNumber(1234.5, noneLocale, options, host: host) == "1234.50")
    }

    @Test func doesNotFormatNumberWithOtherOptionsIfNumberFormatIsNone() throws {
        let options = NumberFormatOptions(useGrouping: true)
        #expect(try NumberFormatting.formatNumber(1234.5, noneLocale, options, host: host) == "1234.5")
    }

    @Test func formatsNumericStringWithMoreThan100DecimalPlaces() throws {
        let num = "1." + String(repeating: "0", count: 120)
        let locale = FrontendLocale(language: "en", numberFormat: .system)
        #expect(
            try NumberFormatting.formatNumber(.string(num), locale, host: host) ==
                "1." + String(repeating: "0", count: 100)
        )
        #expect(
            try NumberFormatting.formatNumber(.string(num), host: host) == "1." + String(repeating: "0", count: 100)
        )
    }

    @Test func limitsFractionDigitsTo100ForStringWithMoreDecimalPlaces() {
        let num = "1." + String(repeating: "0", count: 101)
        #expect(
            NumberFormatting.getDefaultFormatOptions(.string(num)) ==
                NumberFormatOptions(minimumFractionDigits: 100, maximumFractionDigits: 100)
        )
    }

    @Test func setsOnlyMaximumFractionDigitsForNumberValue() {
        #expect(NumberFormatting.getDefaultFormatOptions(1234.5) == NumberFormatOptions(maximumFractionDigits: 2))
    }

    @Test func keepsTwoDecimalPlacesOfStringValue() {
        #expect(
            NumberFormatting.getDefaultFormatOptions("1234.50") ==
                NumberFormatOptions(minimumFractionDigits: 2, maximumFractionDigits: 2)
        )
    }

    @Test func mergesDefaultAndOtherOptionsForStringValue() {
        #expect(
            NumberFormatting.getDefaultFormatOptions("1234.50", NumberFormatOptions(currency: "USD")) ==
                NumberFormatOptions(currency: "USD", minimumFractionDigits: 2, maximumFractionDigits: 2)
        )
    }

    @Test func keepsMaximumFractionDigitsWhenThatIsTheOnlyOption() {
        #expect(
            NumberFormatting.getDefaultFormatOptions("1234.50", NumberFormatOptions(maximumFractionDigits: 0)) ==
                NumberFormatOptions(maximumFractionDigits: 0)
        )
    }

    @Test func maximumIsTwoWhenOnlyMinimumFractionDigitsIsProvided() {
        #expect(
            NumberFormatting.getDefaultFormatOptions("1234.50", NumberFormatOptions(minimumFractionDigits: 1)) ==
                NumberFormatOptions(minimumFractionDigits: 1, maximumFractionDigits: 2)
        )
    }

    @Test func maximumFractionDigitsIsZeroWhenStateAndStepAreIntegers() {
        #expect(
            NumberFormatting.getNumberFormatOptions(state: "3.0", attributes: ["step": 1]) ==
                NumberFormatOptions(maximumFractionDigits: 0)
        )
    }

    @Test func noOptionsWhenStepIsNotAnInteger() {
        #expect(NumberFormatting.getNumberFormatOptions(state: "3.0", attributes: ["step": 0.5]) == nil)
    }

    @Test func noOptionsWhenStateIsNotAnInteger() {
        #expect(NumberFormatting.getNumberFormatOptions(state: "3.5", attributes: nil) == nil)
    }

    @Test func noOptionsWhenThereIsNoStepAttribute() {
        #expect(NumberFormatting.getNumberFormatOptions(state: "3.0", attributes: nil) == nil)
    }
}
