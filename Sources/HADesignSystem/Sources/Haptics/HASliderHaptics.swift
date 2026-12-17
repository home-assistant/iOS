/// When a slider is felt as it is dragged: at every step while its steps are few, at every tenth
/// of its range when they are many, and where it reaches an end.
///
/// A slider with a hundred positions that ticked at each would buzz; one with five that did not
/// would feel dead.
public enum HASliderHaptics {
    /// How many steps a slider can have and still tick at each of them.
    static let fewSteps = 20.0

    /// - Returns: what moving a slider from one value to another feels like, if anything.
    public static func haptic(from old: Double, to new: Double, scale: HASliderScale) -> HAHaptic? {
        guard new != old, scale.max > scale.min else { return nil }
        if new <= scale.min || new >= scale.max {
            return .limit
        }
        let range = scale.max - scale.min
        let hasFewSteps = scale.step > 0 && range / scale.step <= fewSteps
        // The tenth of the range the value is in, counted from the start.
        let notch: (Double) -> Double = { (($0 - scale.min) / range * 10).rounded(.down) }
        return hasFewSteps || notch(new) != notch(old) ? .step : nil
    }
}
