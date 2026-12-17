import Foundation

/// How the user wants numbers written, the frontend's `NumberFormat` (`src/data/translation.ts`).
///
/// The raw values are what the server stores in the user's `language` data.
public enum FrontendNumberFormat: String, CaseIterable, Hashable, Sendable {
    /// Follow the conventions of the user's language.
    case language
    /// Follow the conventions of the device.
    case system
    /// `1,234,567.89`
    case commaDecimal = "comma_decimal"
    /// `1.234.567,89`
    case decimalComma = "decimal_comma"
    /// `1'234'567.89`
    case quoteDecimal = "quote_decimal"
    /// `1 234 567,89`
    case spaceComma = "space_comma"
    /// `1234567.89`: a decimal point and no grouping, whatever the language.
    case none
    /// A value this package does not know. It formats like `language`, which is what the frontend's
    /// `default:` branch does with a value it has no case for.
    case unknown

    /// Maps what the server stores to a case, and anything unmapped to `unknown`.
    public init(serverValue: String) {
        self = Self(rawValue: serverValue) ?? .unknown
    }
}
