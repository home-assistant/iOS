#if os(watchOS)
import SwiftUI

/// Something that is not a button, and can be held where holding does something.
struct WatchHoldableModifier: ViewModifier {
    @Environment(\.watchHoldAction) private var onHold

    func body(content: Content) -> some View {
        if let onHold {
            content.onLongPressGesture(perform: onHold)
        } else {
            content
        }
    }
}

public extension View {
    /// Lets a row that does nothing when it is tapped be held inside a `watchHoldPrompt`. A row that is a
    /// button has the ``SwiftUI/View/watchHoldableButtonStyle()`` instead.
    func watchHoldable() -> some View {
        modifier(WatchHoldableModifier())
    }
}
#endif
