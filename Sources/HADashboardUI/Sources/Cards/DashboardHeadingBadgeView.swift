import SwiftUI

/// One badge of a heading: a button, or an entity's state.
struct DashboardHeadingBadgeView: View {
    @EnvironmentObject private var context: DashboardContext

    let badge: HADashboardHeadingBadge

    var body: some View {
        switch badge.content {
        case let .button(button):
            HAHeadingButtonBadge(
                text: button.text,
                icon: button.icon
                    .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .helpCircleOutlineIcon) },
                color: DashboardColor.color(named: button.color),
                label: button.label,
                action: { context.run(button.tapAction, doubleTap: button.doubleTapAction) }
            )
            .haHoldAction(context.hold(button.holdAction), isOverButton: true)
        case let .entity(entity):
            DashboardHeadingEntityBadgeView(badge: entity, entity: context.states.observable(for: entity.entity))
        case .error, .unknown:
            EmptyView()
        }
    }
}

#Preview {
    DashboardHeadingBadgeView(badge: DashboardPreviewFixtures.headingButtonBadge)
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
