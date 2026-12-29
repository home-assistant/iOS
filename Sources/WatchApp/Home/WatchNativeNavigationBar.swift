import Shared
import SwiftUI

private struct WatchNativeNavigationBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(false)
            .modify { view in
                if #available(watchOS 11.0, *) {
                    view.toolbarVisibility(.visible, for: .navigationBar)
                } else {
                    view.toolbar(.visible, for: .navigationBar)
                }
            }
    }
}

extension View {
    /// Asks for the system navigation bar — the title, the back chevron, and the edge swipe that
    /// comes with them — on a screen pushed inside the watch home's `NavigationStack`.
    ///
    /// Folders and areas hide the bar to draw a header of their own, as the root does before
    /// watchOS 10. From watchOS 26 on, that choice applies to them alone and the screens they push get
    /// their bar back by themselves; before it, those inherit the hidden bar and come up with no way
    /// back at all, so every pushed screen has to state the visibility it wants rather than assume the
    /// default.
    func watchNativeNavigationBar() -> some View {
        modifier(WatchNativeNavigationBarModifier())
    }
}
