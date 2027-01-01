import HAKit
import SwiftUI

/// One row of an entities card: the app's side of the frontend's `hui-*-entity-row` family.
///
/// A row that can be switched gets a switch, a cover its buttons and a lock its button. Every other
/// row reads its state.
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
        HAEntityRow(
            name: presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
                ?? presenter.name(entityId: row.entity, entity: state),
            icon: presenter.icon(entityId: row.entity, entity: state, override: row.icon),
            color: presenter.badgeColor(entity: state),
            secondary: secondary(of: state),
            onTap: { context.run(
                row.tapAction,
                entityId: row.entity,
                fallback: .moreInfo(entityId: nil),
                doubleTap: row.doubleTapAction
            ) }
        ) {
            trailing(of: state)
        }
        .haHoldAction(context.hold(row.holdAction, entityId: row.entity))
    }

    /// The row's second line, which `secondary_info` asks for.
    private func secondary(of state: HAEntity?) -> String? {
        row.secondaryInfo.flatMap { words in
            context.presenter.text(
                .parts(words.map(HADashboardEntityContentPart.init(stateContentWord:))),
                defaultParts: [],
                entityId: row.entity,
                entity: state
            )
        }
    }

    @ViewBuilder private func trailing(of state: HAEntity?) -> some View {
        if let state {
            if let toggle = DashboardEntityRowToggle(entity: state) {
                toggle
            } else {
                switch Domain(rawValue: DashboardEntityState.domain(of: row.entity)) {
                case .cover:
                    DashboardCoverRowControls(entity: state)
                case .lock:
                    DashboardLockRowButton(entity: state, confirmation: row.confirmation)
                default:
                    Text(context.presenter.stateText(state))
                }
            }
        } else {
            Text(context.strings.entityNotFound)
        }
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
