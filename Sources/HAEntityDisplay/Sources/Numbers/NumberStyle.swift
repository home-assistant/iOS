import Foundation

/// What kind of number is being written, the `style` of `Intl.NumberFormatOptions` as far as the
/// frontend's entity display uses it.
public enum NumberStyle: String, CaseIterable, Hashable, Sendable {
    case decimal
    /// An amount of money, written with the symbol of ``NumberFormatOptions/currency``.
    case currency
}
