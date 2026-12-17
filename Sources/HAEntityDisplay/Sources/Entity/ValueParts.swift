import Foundation

/// A port of the frontend's `src/common/entity/value_parts.ts`: reading the value and the unit
/// back out of the parts of a displayed value.
public enum ValueParts {
    /// Joins every part except the unit, keeping native order so the sign and grouping stay with
    /// the value (e.g. "-2,548.14").
    public static func valueFromParts(_ parts: [ValuePart]) -> String {
        trimmed(parts.filter { $0.type != .unit }.map(\.value).joined())
    }

    /// The unit, or an empty string when there is none.
    public static func unitFromParts(_ parts: [ValuePart]) -> String {
        parts.first { $0.type == .unit }?.value ?? ""
    }

    /// Whether the unit sits before or after the value in the locale's native order (e.g. "$5" /
    /// "€ 5" → before, "5 €" / "5 %" → after).
    public static func unitPosition(_ parts: [ValuePart]) -> UnitPosition {
        guard let unitIndex = parts.firstIndex(where: { $0.type == .unit }),
              let lastValueIndex = parts.lastIndex(where: { $0.type == .value }) else {
            return .after
        }
        return unitIndex < lastValueIndex ? .before : .after
    }

    /// JavaScript's `trim`, which also takes off the no-break spaces that sit next to units.
    private static func trimmed(_ string: String) -> String {
        var whitespace = CharacterSet.whitespacesAndNewlines
        whitespace.insert(charactersIn: "\u{FEFF}\u{2028}\u{2029}")
        return string.trimmingCharacters(in: whitespace)
    }
}
