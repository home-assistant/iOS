import SwiftUI

public extension View {
    /// Plays a haptic when the view is tapped, beside whatever the tap does: for a button whose
    /// action is someone else's closure. It goes on the button itself: on a button's label it
    /// would take the tap away from the button.
    func haHapticOnTap(_ haptic: HAHaptic = .tap) -> some View {
        simultaneousGesture(TapGesture().onEnded {
            HADesignSystemEnvironment.current.playHaptic(haptic)
        })
    }
}
