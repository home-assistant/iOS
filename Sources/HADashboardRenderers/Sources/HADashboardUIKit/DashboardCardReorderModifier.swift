import SwiftUI
import UniformTypeIdentifiers

/// Lets the cards of a view be held and dragged between the others, which make room for it as it goes.
struct DashboardCardReorderModifier: ViewModifier {
    static let space = "dashboard-cards"

    @Environment(\.dashboardCardMover) private var mover
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The cards as the configuration has them.
    let arrangement: DashboardCardArrangement
    @ObservedObject var drag: DashboardCardDrag

    func body(content: Content) -> some View {
        if let mover {
            content
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: DashboardCardAreaHeightKey.self, value: proxy.size.height)
                    }
                }
                .onPreferenceChange(DashboardCardAreaHeightKey.self) { height in
                    MainActor.assumeIsolated {
                        drag.laidOut(height: height)
                    }
                }
                // The cards can take less room in another order: a column less, or a shorter one. The
                // finger would then be out of the view, everything would go back, and it would be in it again.
                .frame(maxWidth: .infinity, minHeight: drag.minimumHeight, alignment: .top)
                .coordinateSpace(name: Self.space)
                .onPreferenceChange(DashboardCardFramesKey.self) { frames in
                    MainActor.assumeIsolated {
                        drag.frames = frames
                    }
                }
                // The gaps between the cards are the view's too.
                .contentShape(.interaction, Rectangle())
                .onDrop(of: [.text], delegate: DashboardCardDropDelegate(
                    drag: drag,
                    arrangement: arrangement,
                    mover: mover,
                    animation: reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.85)
                ))
        } else {
            content
        }
    }
}
