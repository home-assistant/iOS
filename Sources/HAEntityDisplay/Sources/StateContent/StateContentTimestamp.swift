import Foundation

/// A moment in time among the pieces of a state content, which the frontend renders with its
/// `hui-timestamp-display` element.
///
/// For the relative and total formats the text depends on the current time ("5 minutes ago"), and
/// the frontend rewrites it every second. A renderer that wants the same keeps this value and asks
/// for its text again; ``TimestampRenderingType/isInterval`` says when that is needed.
public struct StateContentTimestamp: Hashable, Sendable {
    /// The moment, or `nil` when the entity's value is not a date. That reads "Invalid timestamp".
    public var date: Date?
    public var format: TimestampRenderingFormat
    /// Whether the first letter of a relative or total time is put in upper case ("Yesterday").
    public var capitalize: Bool

    public init(date: Date?, format: TimestampRenderingFormat = .relative, capitalize: Bool = false) {
        self.date = date
        self.format = format
        self.capitalize = capitalize
    }
}
