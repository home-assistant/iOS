import SwiftUI

/// One row of an entities card: the app's side of the frontend's `hui-*-entity-row` family.
///
/// A row that can be switched gets a switch; every other row reads its state.
struct DashboardEntityRowView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let row: HADashboardEntityRow

    init(row: HADashboardEntityRow, entity: DashboardEntityObservable) {
        self.row = row
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let domain = DashboardEntityState.domain(of: row.entity)
        let isUnavailable = [nil, "unavailable"].contains(state?.state)
        HAEntityRow(
            name: presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
                ?? presenter.name(entityId: row.entity, entity: state),
            icon: presenter.icon(entityId: row.entity, entity: state, override: row.icon),
            color: presenter.color(entity: state),
            onTap: { context.run(
                row.tapAction,
                entityId: row.entity,
                fallback: .moreInfo(entityId: nil),
                doubleTap: row.doubleTapAction
            ) }
        ) {
            if Domain(rawValue: domain)?.hasToggleRow == true, !isUnavailable, let state {
                // `hui-toggle-entity-row`: the frontend's small switch, or its two buttons for an
                // entity that cannot say which state it is in.
                DashboardEntityToggle(
                    entity: state,
                    toggle: StateCardToggle(
                        isOn: state.state == "on",
                        isAssumed: state.attributes.dictionary["assumed_state"] as? Bool == true,
                        isStateKnown: EntityActivityState(rawValue: state.state) != .unknown
                    )
                )
            } else {
                Text(state.map(presenter.stateText) ?? context.strings.entityNotFound)
                    .foregroundStyle(.secondary)
            }
        }
        .haHoldAction(context.hold(row.holdAction, entityId: row.entity))
    }
}

#Preview {
    if let row = HADashboardEntitiesCard(value: ["entities": ["light.ceiling"]]).entityRows.first {
        DashboardEntityRowView(
            row: row,
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
