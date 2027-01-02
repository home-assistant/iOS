#if os(watchOS)
import HADashboardKit
import SwiftUI

/// Keeps what a summary counts up to date for as long as it is on screen, see
/// ``WatchDashboardSummaryUpdates``.
struct WatchDashboardSummaryUpdatesModifier: ViewModifier {
    @Environment(\.watchDashboardSummaryUpdates) private var updates
    /// What was started and has yet to be stopped.
    @State private var started: HADashboardHomeSummaryCard?
    @State private var hasAppeared = false
    /// Whether it is scrolled into view. A section is laid out as a whole, so its cards appear long before.
    @State private var isInView = WatchScrollVisibilityModifier.isInViewAtFirst
    let card: HADashboardHomeSummaryCard

    func body(content: Content) -> some View {
        content
            .modifier(WatchScrollVisibilityModifier(isInView: $isInView))
            .onAppear {
                hasAppeared = true
                update(card, isOnScreen: isInView)
            }
            .onDisappear {
                hasAppeared = false
                update(card, isOnScreen: false)
            }
            .onChange(of: isInView) { newValue in
                update(card, isOnScreen: hasAppeared && newValue)
            }
            .onChange(of: card) { newValue in
                update(newValue, isOnScreen: hasAppeared && isInView)
            }
    }

    private func update(_ card: HADashboardHomeSummaryCard, isOnScreen: Bool) {
        let wanted = isOnScreen ? card : nil
        guard wanted != started else {
            return
        }
        let previous = started
        started = wanted
        // In this order, so that what both count is never without.
        if let wanted {
            updates.start(wanted)
        }
        if let previous {
            updates.stop(previous)
        }
    }
}

extension View {
    /// Keeps what this summary counts up to date while the view is on screen.
    func updatesSummary(_ card: HADashboardHomeSummaryCard) -> some View {
        modifier(WatchDashboardSummaryUpdatesModifier(card: card))
    }
}
#endif
