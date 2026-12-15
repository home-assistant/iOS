import Shared
import SwiftUI

/// An entity badge in a view's header: the app's side of the frontend's `hui-entity-badge`.
struct DashboardEntityBadgeView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let badge: LovelaceEntityBadge

    init(badge: LovelaceEntityBadge, entity: DashboardEntityObservable) {
        self.badge = badge
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = presenter.text(
            badge.stateContent,
            defaultParts: [.state(variant: nil)],
            entityId: badge.entity,
            entity: entity.entity
        )
        let name = presenter.text(badge.name, defaultParts: [], entityId: badge.entity, entity: entity.entity)
            ?? presenter.name(entityId: badge.entity, entity: entity.entity)
        HABadge(
            badge.showsState ? state ?? "" : name,
            icon: badge.showsIcon
                ? presenter.icon(entityId: badge.entity, entity: entity.entity, override: badge.icon)
                : nil,
            // With the state shown, the name is the small caption above it.
            label: badge.showsName && badge.showsState ? name : nil,
            color: DashboardColor.color(named: badge.color) ?? presenter.color(entity: entity.entity),
            action: { context.run(badge.tapAction, entityId: badge.entity, fallback: .moreInfo(entityId: nil)) }
        )
    }
}

#Preview {
    if let badge = LovelaceEntityBadge(value: ["entity": "sensor.living_room_temperature", "color": "red"]) {
        DashboardEntityBadgeView(
            badge: badge,
            entity: DashboardPreviewFixtures.context.states.observable(for: "sensor.living_room_temperature")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
