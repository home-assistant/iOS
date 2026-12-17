#if !os(watchOS)
import Foundation

/// One line of the sun's details: what it tells, when that is from now where it is a moment, and
/// its value.
public struct HAMoreInfoSunRow: Identifiable {
    public let id: String
    public let label: String
    /// The moment the line is about, written beside its label as a time from now: "in 12 hours".
    public let date: Date?
    public let value: String

    public init(id: String, label: String, date: Date? = nil, value: String) {
        self.id = id
        self.label = label
        self.date = date
        self.value = value
    }
}
#endif
