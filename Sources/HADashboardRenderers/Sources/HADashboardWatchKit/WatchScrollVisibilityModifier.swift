#if os(watchOS)
import SwiftUI

/// Tells whether a view is scrolled into view, on the systems that can say.
struct WatchScrollVisibilityModifier: ViewModifier {
    @Binding var isInView: Bool

    /// Where there is no telling whether it is in view, it is for as long as it is there.
    static var isInViewAtFirst: Bool {
        if #available(watchOS 11.0, *) {
            return false
        }
        return true
    }

    func body(content: Content) -> some View {
        if #available(watchOS 11.0, *) {
            content
                .onScrollVisibilityChange(threshold: 0.01) { isVisible in
                    isInView = isVisible
                }
        } else {
            content
        }
    }
}
#endif
