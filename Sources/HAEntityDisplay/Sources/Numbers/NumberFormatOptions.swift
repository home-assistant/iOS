import Foundation

/// How to write a number, the subset of `Intl.NumberFormatOptions` the frontend's entity display
/// passes around.
///
/// A property left `nil` is one the JavaScript object does not have.
public struct NumberFormatOptions: Hashable, Sendable {
    public var style: NumberStyle?
    /// The ISO 4217 code of the currency, for ``NumberStyle/currency``.
    public var currency: String?
    public var minimumFractionDigits: Int?
    public var maximumFractionDigits: Int?
    /// Whether thousands are separated. `nil` leaves it to the locale.
    public var useGrouping: Bool?

    public init(
        style: NumberStyle? = nil,
        currency: String? = nil,
        minimumFractionDigits: Int? = nil,
        maximumFractionDigits: Int? = nil,
        useGrouping: Bool? = nil
    ) {
        self.style = style
        self.currency = currency
        self.minimumFractionDigits = minimumFractionDigits
        self.maximumFractionDigits = maximumFractionDigits
        self.useGrouping = useGrouping
    }
}
