import SwiftUI

/// An entity's state beside a heading: the app's side of the frontend's `hui-entity-heading-badge`.
struct DashboardHeadingEntityBadgeView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let badge: HADashboardHeadingEntityBadge

    init(badge: HADashboardHeadingEntityBadge, entity: DashboardEntityObservable) {
        self.badge = badge
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let text = presenter.text(
            badge.content,
            defaultParts: [.state(variant: nil)],
            entityId: badge.entity,
            entity: entity.entity
        )
        HAHeadingBadge(
            text ?? "",
            icon: badge.showsIcon
                ? presenter.icon(entityId: badge.entity, entity: entity.entity, override: badge.icon)
                : nil,
            color: DashboardColor.color(named: badge.color) ?? .secondary,
            action: badge.tapAction?.isActionable == true
                ? { context.run(badge.tapAction, entityId: badge.entity, doubleTap: badge.doubleTapAction) }
                : nil
        )
        .haHoldAction(context.hold(badge.holdAction, entityId: badge.entity), isOverButton: true)
    }
}

#Preview {
    if let badge = HADashboardHeadingEntityBadge(value: ["entity": "sensor.remote_battery"]) {
        DashboardHeadingEntityBadgeView(
            badge: badge,
            entity: DashboardPreviewFixtures.context.states.observable(for: "sensor.remote_battery")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
