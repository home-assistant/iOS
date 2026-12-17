import Foundation

/// A port of the frontend's `src/common/number/round.ts`.
public enum NumberRounding {
    /// Rounds to a number of decimals the way JavaScript's `Math.round` does: halves go up, also
    /// for negative numbers.
    public static func round(_ value: Double, precision: Int = 2) -> Double {
        let factor = pow(10, Double(precision))
        return JSNumber.round(value * factor) / factor
    }
}
