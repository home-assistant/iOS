import Foundation

/// A piece of a formatted number, an element of what `Intl.NumberFormat.formatToParts` returns.
public struct NumberPart: Hashable, Sendable {
    public var type: NumberPartType
    public var value: String

    public init(type: NumberPartType, value: String) {
        self.type = type
        self.value = value
    }
}
