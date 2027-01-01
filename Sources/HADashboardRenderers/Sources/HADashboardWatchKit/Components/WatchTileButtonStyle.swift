#if os(watchOS)
import SwiftUI

/// A button on the platter every tile is on.
struct WatchTileButtonStyle: ButtonStyle {
    var tint: Color?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .modifier(WatchTilePlatterModifier(tint: tint, isPressed: configuration.isPressed))
    }
}

#Preview {
    Button("Tile") {}
        .buttonStyle(WatchTileButtonStyle())
}
#endif
