#if os(watchOS)
import SwiftUI

/// The platter every tile is on, which gives a little while it is pressed.
struct WatchTilePlatterModifier: ViewModifier {
    var tint: Color?
    let isPressed: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: WatchDashboardMetrics.cornerRadius, style: .continuous)
        content
            .background(tint?.opacity(0.3) ?? Color.white.opacity(0.14), in: shape)
            .contentShape(shape)
            .scaleEffect(isPressed ? 0.96 : 1)
            .opacity(isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.15), value: isPressed)
    }
}

#Preview {
    Text(verbatim: "Tile")
        .padding()
        .modifier(WatchTilePlatterModifier(isPressed: false))
}
#endif
