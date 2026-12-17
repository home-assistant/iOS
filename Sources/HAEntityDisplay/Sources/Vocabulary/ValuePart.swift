import Foundation

/// A piece of a displayed value, the frontend's `ValuePart` (`src/types.ts`).
///
/// A state or attribute comes apart into these so a renderer can set the unit smaller than the
/// value, or leave it out. Joined in order they are the full text.
public struct ValuePart: Hashable, Sendable {
    public var type: ValuePartType
    public var value: String

    public init(type: ValuePartType, value: String) {
        self.type = type
        self.value = value
    }
}
