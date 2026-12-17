import SwiftUI

private struct HAControlCornerRadiusKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

public extension EnvironmentValues {
    /// The corner radius the controls inside a container take from it, over their own.
    ///
    /// The frontend's controls each have a radius of their own, and a container can give them
    /// another: a card's features set `--feature-border-radius` on every button, slider and select
    /// they hold. `nil` leaves each control its own.
    var haControlCornerRadius: CGFloat? {
        get { self[HAControlCornerRadiusKey.self] }
        set { self[HAControlCornerRadiusKey.self] = newValue }
    }
}
