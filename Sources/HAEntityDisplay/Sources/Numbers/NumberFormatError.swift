import Foundation

/// The options `Intl.NumberFormat` refuses with a `RangeError`.
///
/// The frontend relies on some of these: a monetary sensor whose unit is not a currency code fails
/// to format as money, and is then written as a plain number with its unit.
public enum NumberFormatError: Error, Hashable, Sendable {
    /// A number of fraction digits outside 0 to 100.
    case fractionDigitsOutOfRange(Int)
    /// More minimum than maximum fraction digits.
    case minimumFractionDigitsAboveMaximum(minimum: Int, maximum: Int)
    /// The currency style without a currency.
    case missingCurrency
    /// A currency that is not three letters.
    case invalidCurrency(String)
}
