import SwiftUI

/// A state with a few large choices under it: a disarmed alarm and the ways to arm it.
struct WatchEntityTilesView: View {
    let model: WatchEntityTiles
    let onAction: (WatchEntityAction) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text(verbatim: model.title)
                    .font(.system(size: 26, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 8)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible())], spacing: 6) {
                    ForEach(model.tiles) { tile in
                        WatchEntityTileButton(tile: tile, color: model.color, onAction: onAction)
                    }
                }
            }
            .padding(.horizontal, 6)
        }
    }
}

#Preview {
    WatchEntityTilesView(
        model: .init(
            title: "Disarmed",
            tiles: [
                .init(id: "home", icon: .shieldHomeIcon, title: "Home", action: .refresh),
                .init(id: "away", icon: .shieldLockIcon, title: "Away", action: .refresh),
            ],
            color: .green
        ),
        onAction: { _ in }
    )
    .frame(width: 208, height: 248)
    .background(.black)
}
