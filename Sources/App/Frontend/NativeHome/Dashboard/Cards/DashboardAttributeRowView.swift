import HAKit
import Shared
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
            color: presenter.color(entity: state),
            onTap: { context.perform(.moreInfo(entityId: row.entity)) }
        ) {
            Text(value(of: state) ?? "—")
                .foregroundStyle(.secondary)
        }
    }

    /// The attribute as text between the row's prefix and suffix, or `nil` when the entity has
    /// no such attribute.
    private func value(of state: HAEntity?) -> String? {
        guard let state, let value = state.attributes.dictionary[row.attribute], !(value is NSNull) else {
            return nil
        }
        let text = HADashboardValue(any: value).stringValue ?? String(describing: value)
        return (row.prefix ?? "") + text + (row.suffix ?? "")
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
