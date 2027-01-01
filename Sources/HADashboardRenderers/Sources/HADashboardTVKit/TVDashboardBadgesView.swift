#if os(tvOS)
import SwiftUI

/// The badges at the top of a view, in a row that scrolls sideways when it is longer than the screen.
struct TVDashboardBadgesView: View {
    @EnvironmentObject private var context: DashboardContext

    let badges: [HADashboardBadge]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 20) {
                ForEach(badges) { badge in
                    if case let .entity(entity) = badge.content {
                        if badge.visibility.isEmpty {
                            TVEntityBadgeView(badge: entity, entity: context.states.observable(for: entity.entity))
                        } else {
                            TVDashboardConditional(conditions: badge.visibility, states: context.states) {
                                TVEntityBadgeView(badge: entity, entity: context.states.observable(for: entity.entity))
                            }
                        }
                    }
                }
            }
        }
        .scrollClipDisabled()
        .focusSection()
    }
}

#Preview {
    TVDashboardBadgesView(badges: TVDashboardPreviewFixtures.view.badges)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
