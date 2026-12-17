import Foundation

/// What a piece of a formatted number is, the part types of `Intl.NumberFormat.formatToParts`
/// that the formats used here can produce.
public enum NumberPartType: String, CaseIterable, Hashable, Sendable {
    case integer
    case group
    case decimal
    case fraction
    case minusSign
    case plusSign
    case currency
    case percentSign
    case infinity
    case nan
    /// Anything that is not part of the number: spacing, or text that could not be formatted.
    case literal
}
