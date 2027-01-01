import SwiftUI

/// A row showing one attribute of an entity in place of its state: the app's side of the
/// frontend's `hui-attribute-row`.
struct DashboardAttributeRowView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let row: HADashboardAttributeRow

    init(row: HADashboardAttributeRow, entity: DashboardEntityObservable) {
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
            onTap: { context.perform(.moreInfo(entityId: row.entity)) }
        ) {
            Text(EntityAttributeText.text(row.attribute, of: state, prefix: row.prefix, suffix: row.suffix) ?? "—")
        }
    }
}

#Preview {
    if let row = HADashboardEntitiesCard(value: [
        "entities": [["type": "attribute", "entity": "light.ceiling", "attribute": "brightness"]],
    ]).rows.first, case let .attribute(attribute) = row.content {
        DashboardAttributeRowView(
            row: attribute,
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
