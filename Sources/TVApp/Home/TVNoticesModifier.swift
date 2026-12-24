import Shared
import SwiftUI

/// Says over a page what cannot be seen on it: that the server is away, or that the tile with focus
/// can be held for its details. The first matters more, and is the only one while both hold.
struct TVNoticesModifier: ViewModifier {
    @ObservedObject var model: TVHomeModel
    /// Whether the user has found out that a tile can be held, which ends the hint for good.
    @AppStorage("hasHeldTile") private var hasHeldTile = false
    @FocusedValue(\.tvTileActsWhenSelected) private var tileActsWhenSelected

    func body(content: Content) -> some View {
        content
            .environment(\.tvTileWasHeld) { hasHeldTile = true }
            .overlay(alignment: .bottom) {
                if let notice = model.connectionNotice {
                    TVNoticeView(text: notice, style: .progress)
                } else if tileActsWhenSelected == true, !hasHeldTile {
                    TVNoticeView(text: L10n.TvApp.Home.holdHint, style: .hint)
                }
            }
            .animation(.easeOut(duration: 0.25), value: model.connectionNotice)
            .animation(.easeOut(duration: 0.25), value: tileActsWhenSelected)
            .animation(.easeOut(duration: 0.25), value: hasHeldTile)
    }
}

extension View {
    func tvNotices(for model: TVHomeModel) -> some View {
        modifier(TVNoticesModifier(model: model))
    }
}
