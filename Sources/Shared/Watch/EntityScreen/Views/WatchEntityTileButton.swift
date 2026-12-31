import SwiftUI

/// One of the large choices under a state: a way to arm an alarm.
struct WatchEntityTileButton: View {
    let tile: WatchEntityTiles.Tile
    let color: Color
    let onAction: (WatchEntityAction) -> Void

    func act() {
        onAction(tile.action)
    }

    var body: some View {
        let usesDarkText = WatchEntityScreenBuilder.usesDarkText(on: color)
        Button(action: act) {
            VStack(spacing: 2) {
                WatchEntityIcon(icon: tile.icon, size: 30)
                Text(verbatim: tile.title)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .foregroundStyle(usesDarkText ? Color.black.opacity(0.85) : Color.white)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .background(color, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    WatchEntityTileButton(
        tile: .init(id: "home", icon: .shieldHomeIcon, title: "Home", action: .refresh),
        color: .green,
        onAction: { _ in }
    )
}
