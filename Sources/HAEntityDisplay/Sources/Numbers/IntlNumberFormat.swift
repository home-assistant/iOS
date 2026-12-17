import Foundation

/// `new Intl.NumberFormat(locale, options)` on top of Foundation's number format styles.
///
/// Both ask ICU's number formatter, so separators, digits, signs and currency symbols come from
/// the same data as the browser's.
struct IntlNumberFormat {
    /// `Intl.NumberFormat` throws a `RangeError` for more fraction digits than this.
    static let maximumFractionDigitsLimit = 100

    private let locale: Locale
    private let currency: String?
    private let fractionDigits: ClosedRange<Int>
    private let useGrouping: Bool

    init(locale: Locale, options: NumberFormatOptions) throws {
        self.locale = locale
        self.useGrouping = options.useGrouping ?? true

        // The digits a style has when the options name none: 0 to 3 for a plain number, and the
        // currency's own for money.
        let defaultMinimum: Int
        let defaultMaximum: Int
        switch options.style ?? .decimal {
        case .decimal:
            self.currency = nil
            defaultMinimum = 0
            defaultMaximum = 3
        case .currency:
            guard let code = options.currency else {
                throw NumberFormatError.missingCurrency
            }
            let letters = code.unicodeScalars
            guard letters.count == 3, letters.allSatisfy({ $0.isASCII && $0.properties.isAlphabetic }) else {
                throw NumberFormatError.invalidCurrency(code)
            }
            self.currency = code.uppercased()
            let digits = Self.currencyDigits(code.uppercased())
            defaultMinimum = digits
            defaultMaximum = digits
        }

        for digits in [options.minimumFractionDigits, options.maximumFractionDigits].compactMap({ $0 })
            where !(0 ... Self.maximumFractionDigitsLimit).contains(digits) {
            throw NumberFormatError.fractionDigitsOutOfRange(digits)
        }
        switch (options.minimumFractionDigits, options.maximumFractionDigits) {
        case (nil, nil):
            self.fractionDigits = defaultMinimum ... defaultMaximum
        case let (nil, maximum?):
            self.fractionDigits = min(defaultMinimum, maximum) ... maximum
        case let (minimum?, nil):
            self.fractionDigits = minimum ... max(defaultMaximum, minimum)
        case let (minimum?, maximum?):
            guard minimum <= maximum else {
                throw NumberFormatError.minimumFractionDigitsAboveMaximum(minimum: minimum, maximum: maximum)
            }
            self.fractionDigits = minimum ... maximum
        }
    }

    func format(_ value: Double) -> String {
        if let currency {
            return value.formatted(currencyStyle(currency))
        }
        return value.formatted(decimalStyle)
    }

    func formatToParts(_ value: Double) -> [NumberPart] {
        let attributed: AttributedString
        if let currency {
            attributed = value.formatted(currencyStyle(currency).attributed)
        } else {
            attributed = value.formatted(decimalStyle.attributed)
        }
        return attributed.runs.map { run in
            let text = String(attributed[run.range].characters)
            return NumberPart(type: Self.partType(of: run, text: text, value: value), value: text)
        }
    }

    private var decimalStyle: FloatingPointFormatStyle<Double> {
        // Intl rounds halves away from zero, where Foundation would round them to even.
        FloatingPointFormatStyle<Double>(locale: locale)
            .precision(.fractionLength(fractionDigits))
            .rounded(rule: .toNearestOrAwayFromZero)
            .grouping(useGrouping ? .automatic : .never)
    }

    private func currencyStyle(_ code: String) -> FloatingPointFormatStyle<Double>.Currency {
        FloatingPointFormatStyle<Double>.Currency(code: code, locale: locale)
            .precision(.fractionLength(fractionDigits))
            .rounded(rule: .toNearestOrAwayFromZero)
            .grouping(useGrouping ? .automatic : .never)
    }

    private static func partType(of run: AttributedString.Runs.Run, text: String, value: Double) -> NumberPartType {
        if let symbol = run.numberSymbol {
            switch symbol {
            case .groupingSeparator: return .group
            case .decimalSeparator: return .decimal
            case .sign: return text == "+" ? .plusSign : .minusSign
            case .currency: return .currency
            case .percent: return .percentSign
            @unknown default: return .literal
            }
        }
        if let part = run.numberPart {
            if value.isNaN {
                return .nan
            }
            if value.isInfinite {
                return .infinity
            }
            switch part {
            case .integer: return .integer
            case .fraction: return .fraction
            @unknown default: return .literal
            }
        }
        return .literal
    }

    /// The number of decimals a currency is written with: 2 for most, 0 for the yen.
    private static func currencyDigits(_ code: String) -> Int {
        currencyDigitsLock.lock()
        defer { currencyDigitsLock.unlock() }
        if let digits = currencyDigitsByCode[code] {
            return digits
        }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        let digits = formatter.maximumFractionDigits
        currencyDigitsByCode[code] = digits
        return digits
    }

    private static let currencyDigitsLock = NSLock()
    private static var currencyDigitsByCode: [String: Int] = [:]
}
