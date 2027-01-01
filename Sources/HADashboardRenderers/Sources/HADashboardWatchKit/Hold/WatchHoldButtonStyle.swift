#if os(watchOS)
import SwiftUI

/// A button that can be held as well as tapped.
///
/// It tells the two apart itself. A gesture added to a button instead takes its taps away before watchOS 26,
/// and lets go of a held one as if it had been tapped.
struct WatchHoldButtonStyle: PrimitiveButtonStyle {
    /// Whether the button is a tile, on the platter of one.
    var isTile = false
    let onHold: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        WatchHoldButton(isTile: isTile, onTap: configuration.trigger, onHold: onHold) {
            configuration.label
        }
    }
}

#Preview {
    Button("Tile") {}
        .buttonStyle(WatchHoldButtonStyle(isTile: true) {})
}
#endif
