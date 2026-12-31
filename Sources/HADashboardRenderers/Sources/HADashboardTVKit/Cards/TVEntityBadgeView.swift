#if os(tvOS)
import SwiftUI

/// A badge: an entity's icon and what it says, in a pill.
struct TVEntityBadgeView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable

    private let badge: HADashboardEntityBadge

    init(badge: HADashboardEntityBadge, entity: DashboardEntityObservable) {
        self.badge = badge
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity {
            let presenter = context.presenter
            let content = presenter.text(
                badge.content,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: state.domain),
                entityId: badge.entity,
                entity: state
            )
            Button {
                context.run(badge.tapAction, entityId: badge.entity, fallback: .moreInfo(entityId: nil))
            } label: {
                HStack(spacing: 12) {
                    if badge.showsIcon {
                        MaterialIcon(
                            icon: presenter.icon(entityId: badge.entity, entity: state, override: badge.icon),
                            size: 34
                        )
                        .foregroundStyle(theme.color(presenter.themedColor(entity: state, override: badge.color)))
                    }
                    if let content {
                        TVCardText(text: content)
                            .font(.system(size: 27, weight: .medium))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
            }
            .buttonStyle(TVCardButtonStyle(cornerRadius: 40))
            .accessibilityLabel(
                [presenter.name(entityId: badge.entity, entity: state), content].compactMap { $0 }
                    .joined(separator: ", ")
            )
        }
    }
}

#Preview {
    if let badge = HADashboardEntityBadge(value: ["entity": "sensor.temperature"]) {
        TVEntityBadgeView(
            badge: badge,
            entity: TVDashboardPreviewFixtures.context.states.observable(for: "sensor.temperature")
        )
        .environmentObject(TVDashboardPreviewFixtures.context)
    }
}
#endif
