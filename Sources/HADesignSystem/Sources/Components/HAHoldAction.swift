#if !os(watchOS)
import SwiftUI

/// What holding a finger on something does, where it does anything: the frontend's hold action,
/// which it runs after half a second. Without one the view is left as it is, so that a hold on
/// it stays what the system or its container makes of it.
struct HAHoldAction: ViewModifier {
    let action: (() -> Void)?

    /// How long the frontend waits before a press is a hold: `holdTime` of its `action-handler`.
    static let duration: TimeInterval = 0.5

    func body(content: Content) -> some View {
        if let action {
            content.onLongPressGesture(minimumDuration: Self.duration) {
                HADesignSystemEnvironment.current.playHaptic(.tap)
                action()
            }
        } else {
            content
        }
    }
}

public extension View {
    /// Runs `action` when the view is held for as long as the frontend takes a press for a hold.
    /// With no action the view is unchanged.
    func haHoldAction(_ action: (() -> Void)?) -> some View {
        modifier(HAHoldAction(action: action))
    }
}

#Preview {
    Text(verbatim: "Hold me")
        .padding()
        .haHoldAction {}
}
#endif
