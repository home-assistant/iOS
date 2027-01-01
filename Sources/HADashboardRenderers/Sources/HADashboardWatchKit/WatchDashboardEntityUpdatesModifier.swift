#if os(watchOS)
import SwiftUI

/// Keeps the entities a view is about up to date for as long as it is on screen, see
/// ``WatchDashboardEntityUpdates``.
struct WatchDashboardEntityUpdatesModifier: ViewModifier {
    @Environment(\.watchDashboardEntityUpdates) private var updates
    /// What was started and has yet to be stopped.
    @State private var started: [String] = []
    @State private var hasAppeared = false
    /// Whether it is scrolled into view. A section is laid out as a whole, so its cards appear long before.
    @State private var isInView = WatchScrollVisibilityModifier.isInViewAtFirst
    let entityIds: [String]

    func body(content: Content) -> some View {
        content
            .modifier(WatchScrollVisibilityModifier(isInView: $isInView))
            .onAppear {
                hasAppeared = true
                update(entityIds, isOnScreen: isInView)
            }
            .onDisappear {
                hasAppeared = false
                update(entityIds, isOnScreen: false)
            }
            .onChange(of: isInView) { newValue in
                update(entityIds, isOnScreen: hasAppeared && newValue)
            }
            .onChange(of: entityIds) { newValue in
                update(newValue, isOnScreen: hasAppeared && isInView)
            }
    }

    private func update(_ entityIds: [String], isOnScreen: Bool) {
        let wanted = isOnScreen ? entityIds : []
        guard wanted != started else {
            return
        }
        let previous = started
        started = wanted
        // In this order, so that an entity in both is never without.
        updates.start(wanted)
        updates.stop(previous)
    }
}

extension View {
    /// Keeps these entities up to date while the view is on screen.
    func updatesEntities(_ entityIds: [String?]) -> some View {
        modifier(WatchDashboardEntityUpdatesModifier(entityIds: entityIds.compactMap { $0 }.filter { !$0.isEmpty }))
    }
}
#endif
