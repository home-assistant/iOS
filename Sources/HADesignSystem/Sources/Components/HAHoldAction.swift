#if !os(watchOS)
import SwiftUI

/// What holding a finger on something does, where it does anything: the frontend's hold action,
/// which it runs after half a second. Without one the view is left as it is, so that a hold on
/// it stays what the system or its container makes of it.
struct HAHoldAction: ViewModifier {
    let action: (() -> Void)?
    /// Whether what is held is a button. A button takes a touch for itself and runs on release
    /// however long it lasted, so the hold has to come before it: let go early and the button
    /// still gets its tap.
    var isOverButton = false

    /// How long the frontend waits before a press is a hold: `holdTime` of its `action-handler`.
    static let duration: TimeInterval = 0.5

    func body(content: Content) -> some View {
        if let action, isOverButton {
            content.highPriorityGesture(LongPressGesture(minimumDuration: Self.duration).onEnded { _ in
                HADesignSystemEnvironment.current.playHaptic(.tap)
                action()
            })
        } else if let action {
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
    ///
    /// - Parameter isOverButton: whether the view is a `Button`, which would otherwise run its own
    ///   action when a hold is let go.
    func haHoldAction(_ action: (() -> Void)?, isOverButton: Bool = false) -> some View {
        modifier(HAHoldAction(action: action, isOverButton: isOverButton))
    }
}

#Preview {
    Text(verbatim: "Hold me")
        .padding()
        .haHoldAction {}
}
#endif
