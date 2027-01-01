import SwiftUI

/// Lets a card be held and dragged to another place of its view, where the user may edit it.
struct DashboardCardDragModifier: ViewModifier {
    private static let draggedOpacity = 0.35

    @Environment(\.dashboardCardMover) private var mover
    @ObservedObject var drag: DashboardCardDrag
    let item: DashboardReorderableCard
    /// The list the card is in, from its view on. `nil` for a card that stays where it is.
    let list: DashboardConfigPath?

    func body(content: Content) -> some View {
        // While one is dragged, a card can be in another list than the one it has its place in.
        if let mover, drag.preview != nil || mover.place(of: item.card, in: list) != nil {
            draggable(content)
                // Where it would be dropped, under the one that goes with the finger.
                .opacity(drag.dragged == item.id ? Self.draggedOpacity : 1)
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: DashboardCardFramesKey.self,
                            value: [item.id: proxy.frame(in: .named(DashboardCardReorderModifier.space))]
                        )
                    }
                }
        } else {
            content
        }
    }

    @ViewBuilder
    private func draggable(_ content: Content) -> some View {
        if item.canBeDragged {
            content.dashboardMovable {
                drag.lift(item.id)
                return drag.provider(for: item.id)
            }
        } else {
            content
        }
    }
}

extension View {
    /// Lets the card be dragged to another place of its view, where the user may edit it.
    @ViewBuilder
    func dashboardCardDrag(
        _ item: DashboardReorderableCard,
        in list: DashboardConfigPath?,
        drag: DashboardCardDrag?
    ) -> some View {
        if let drag, list != nil {
            modifier(DashboardCardDragModifier(drag: drag, item: item, list: list))
        } else {
            self
        }
    }
}
