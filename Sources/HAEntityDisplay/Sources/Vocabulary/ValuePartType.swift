import Foundation

/// What a piece of a displayed value is, the `type` of the frontend's `ValuePart`
/// (`src/types.ts`).
public enum ValuePartType: String, CaseIterable, Hashable, Sendable {
    /// The value itself: the number with its sign and separators, or the words of a state.
    case value
    /// Spacing between the value and its unit.
    case literal
    /// The unit, or the currency symbol of a monetary value.
    case unit
}
