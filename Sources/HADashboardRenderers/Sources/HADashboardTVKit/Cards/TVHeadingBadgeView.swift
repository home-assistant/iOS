#if os(tvOS)
import SwiftUI

/// A reading beside a section's title: a room's temperature, say. Only to look at.
struct TVHeadingBadgeView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvIsOnPicture) private var isOnPicture
    @ObservedObject var entity: DashboardEntityObservable

    private let badge: HADashboardHeadingEntityBadge

    init(badge: HADashboardHeadingEntityBadge, entity: DashboardEntityObservable) {
        self.badge = badge
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity {
            let presenter = context.presenter
            HStack(spacing: 8) {
                if badge.showsIcon {
                    MaterialIcon(
                        icon: presenter.icon(entityId: badge.entity, entity: state, override: badge.icon),
                        size: 28
                    )
                }
                if let text = presenter.text(
                    badge.content,
                    defaultParts: [.state(variant: nil)],
                    entityId: badge.entity,
                    entity: state
                ) {
                    Text(text)
                }
            }
            .font(.system(size: 27))
            .foregroundStyle(theme.color(isOnPicture ? .primaryText : .secondaryText))
        }
    }
}

#Preview {
    if let badge = HADashboardHeadingEntityBadge(value: ["entity": "sensor.temperature"]) {
        TVHeadingBadgeView(
            badge: badge,
            entity: TVDashboardPreviewFixtures.context.states.observable(for: "sensor.temperature")
        )
        .environmentObject(TVDashboardPreviewFixtures.context)
    }
}
#endif
