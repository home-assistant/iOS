import SwiftUI

/// The `alert` badge: an entity in one colour while it needs attention and another while it does
/// not.
struct DashboardAlertBadgeView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let badge: HADashboardAlertBadge

    init(badge: HADashboardAlertBadge, entity: DashboardEntityObservable) {
        self.badge = badge
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let isAlert = state.map { SecurityAlertEntity.activeStates(for: badge.entity).contains($0.state) } ?? false
        let name = presenter.text(badge.name, defaultParts: [], entityId: badge.entity, entity: state)
            ?? presenter.name(entityId: badge.entity, entity: state)
        let stateText = state.map(presenter.stateText)
        let content = badge.showsState ? stateText : (badge.showsName ? name : nil)
        HABadge(
            icon: badge.showsIcon ? presenter.icon(entityId: badge.entity, entity: state, override: badge.icon) : nil,
            label: badge.showsState && badge.showsName ? name : nil,
            color: isAlert
                ? DashboardColor.color(named: badge.alertColor) ?? FrontendColors.errorColor.color
                : DashboardColor.color(named: badge.clearColor) ?? .secondary,
            iconOnly: content == nil,
            action: { context.run(
                badge.tapAction,
                entityId: badge.entity,
                fallback: .moreInfo(entityId: nil),
                doubleTap: badge.doubleTapAction
            ) }
        ) {
            Text(content ?? "")
        }
        .haHoldAction(context.hold(badge.holdAction, entityId: badge.entity), isOverButton: true)
        .accessibilityLabel([name, stateText].compactMap { $0 }.joined(separator: ", "))
    }
}

#Preview {
    if let badge = HADashboardAlertBadge(value: ["entity": "lock.front_door", "show_state": true]) {
        DashboardAlertBadgeView(
            badge: badge,
            entity: DashboardPreviewFixtures.context.states.observable(for: "lock.front_door")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
