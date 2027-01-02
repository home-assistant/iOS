import SwiftUI

/// The `glance` card: several entities side by side, each an icon between its name and state.
struct DashboardGlanceCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// A glance follows as many entities as it lists, so it is redrawn with the dashboard's
    /// aggregate cards rather than for each entity.
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardGlanceCard

    init(card: HADashboardGlanceCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    /// The most columns a glance gives itself when its card does not say: the frontend's.
    private static let defaultMaximumColumns = 5

    var body: some View {
        let presenter = context.presenter
        HAGlanceCard(
            title: card.title,
            items: card.entities.map { row in
                let state = states.entity(row.entity)
                return HAGlanceItem(
                    id: row.id,
                    name: presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
                        ?? presenter.name(entityId: row.entity, entity: state),
                    icon: card.showsIcon ? presenter
                        .icon(entityId: row.entity, entity: state, override: row.icon) : nil,
                    color: presenter.badgeColor(entity: state),
                    state: state.map(presenter.stateText)
                )
            },
            columns: max(card.columns ?? min(card.entities.count, Self.defaultMaximumColumns), 1),
            showsNames: card.showsName,
            showsStates: card.showsState,
            onTap: { item in
                guard let row = card.entities.first(where: { $0.id == item.id }) else {
                    return
                }
                context.run(
                    row.tapAction,
                    entityId: row.entity,
                    fallback: .moreInfo(entityId: nil),
                    doubleTap: row.doubleTapAction
                )
            },
            onHold: { item in
                card.entities.first { $0.id == item.id }.flatMap { context.hold($0.holdAction, entityId: $0.entity) }
            }
        )
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(
        yaml: "type: glance\ntitle: Living room\nentities:\n  - light.ceiling\n  - cover.blinds\n  - lock.front_door"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
