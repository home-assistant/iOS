import SwiftUI

/// One badge of a view's header, whichever type it is, there or not as its conditions say.
struct DashboardBadgeView: View {
    @EnvironmentObject private var context: DashboardContext

    let badge: HADashboardBadge

    var body: some View {
        if badge.visibility.isEmpty {
            content
                .dashboardTapSource(id: "badge/\(badge.id)")
        } else {
            DashboardConditional(conditions: badge.visibility, states: context.states) {
                content
                    .dashboardTapSource(id: "badge/\(badge.id)")
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch badge.content {
        case let .entity(entityBadge):
            DashboardEntityBadgeView(badge: entityBadge, entity: context.states.observable(for: entityBadge.entity))
        case let .shortcut(shortcut):
            DashboardShortcutBadgeView(badge: shortcut)
        case let .alert(alert):
            DashboardAlertBadgeView(badge: alert, entity: context.states.observable(for: alert.entity))
        case .stateLabel, .entityFilter, .energyTotal, .error, .unknown:
            // Read by the parser and not drawn yet.
            EmptyView()
        }
    }
}

#Preview {
    DashboardBadgeView(badge: DashboardPreviewFixtures.view(atPath: "areas-living_room").badges[0])
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
