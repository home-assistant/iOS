#if os(watchOS)
import SwiftUI

/// What ``WatchHoldButtonStyle`` draws: the label, which follows the finger while it is down.
struct WatchHoldButton<Label: View>: View {
    @State private var isPressed = false
    let isTile: Bool
    let onTap: () -> Void
    let onHold: () -> Void
    @ViewBuilder let label: Label

    var body: some View {
        Group {
            if isTile {
                label.modifier(WatchTilePlatterModifier(isPressed: isPressed))
            } else {
                label.opacity(isPressed ? 0.8 : 1)
            }
        }
        .onTapGesture(perform: onTap)
        .onLongPressGesture(perform: onHold) { isPressed = $0 }
    }
}

#Preview {
    WatchHoldButton(isTile: true, onTap: {}, onHold: {}) {
        Text(verbatim: "Ceiling light")
            .padding()
    }
}
#endif
