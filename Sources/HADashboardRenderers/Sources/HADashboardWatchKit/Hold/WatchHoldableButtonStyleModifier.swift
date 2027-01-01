#if os(watchOS)
import SwiftUI

extension EnvironmentValues {
    /// What holding the buttons of a tile or a row does, set by ``WatchHoldPromptModifier``.
    @Entry var watchHoldAction: (() -> Void)?
}

/// A button that can be held where holding does something, and the usual one everywhere else.
struct WatchHoldableButtonStyleModifier: ViewModifier {
    @Environment(\.watchHoldAction) private var onHold
    var isTile = false

    func body(content: Content) -> some View {
        if let onHold {
            content.buttonStyle(WatchHoldButtonStyle(isTile: isTile, onHold: onHold))
        } else if isTile {
            content.buttonStyle(WatchTileButtonStyle())
        } else {
            content.buttonStyle(.plain)
        }
    }
}

public extension View {
    /// The plain style, for buttons that can also be held inside ``watchHoldPrompt(entityId:)``.
    func watchHoldableButtonStyle() -> some View {
        modifier(WatchHoldableButtonStyleModifier())
    }
}
#endif
