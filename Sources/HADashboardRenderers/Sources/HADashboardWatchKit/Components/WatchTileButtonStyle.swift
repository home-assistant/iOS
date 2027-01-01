#if os(watchOS)
import SwiftUI

/// The platter every tile is on, which gives a little when it is pressed.
struct WatchTileButtonStyle: ButtonStyle {
    var tint: Color?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                tint?.opacity(0.3) ?? Color.white.opacity(0.14),
                in: RoundedRectangle(cornerRadius: WatchDashboardMetrics.cornerRadius, style: .continuous)
            )
            .contentShape(RoundedRectangle(cornerRadius: WatchDashboardMetrics.cornerRadius, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    Button("Tile") {}
        .buttonStyle(WatchTileButtonStyle())
}
#endif
