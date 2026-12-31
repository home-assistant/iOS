import Shared
import SwiftUI

/// Puts a screen's buttons in the system's bars: one at the top right, up to three at the bottom.
/// The bottom bar exists from watchOS 10; before that the screen draws the buttons itself.
struct WatchEntityBars: ViewModifier {
    let screen: WatchEntityScreen?
    let onAction: (WatchEntityAction) -> Void

    /// Whether the system has a bottom bar to put buttons in.
    static var isAvailable: Bool {
        if #available(watchOS 10.0, *) {
            return true
        }
        return false
    }

    func body(content: Content) -> some View {
        if #available(watchOS 10.0, *), let screen {
            content.toolbar {
                if let top = screen.top {
                    ToolbarItem(placement: .topBarTrailing) {
                        WatchEntityBarButton(button: top, onAction: onAction)
                    }
                }
                if screen.hasBottomButtons {
                    ToolbarItemGroup(placement: .bottomBar) {
                        slot(screen.leading)
                        slot(screen.center)
                        slot(screen.trailing)
                    }
                }
            }
        } else {
            content
        }
    }

    @ViewBuilder
    private func slot(_ button: WatchEntityButton?) -> some View {
        if let button {
            WatchEntityBarButton(button: button, onAction: onAction)
        } else {
            Spacer()
        }
    }
}
