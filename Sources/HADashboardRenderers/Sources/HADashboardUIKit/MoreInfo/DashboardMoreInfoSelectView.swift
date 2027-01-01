import HAKit
import SwiftUI

/// The details of a choice among options: the entity's badge beside a menu of them. The app's
/// side of the frontend's `state-card-select` and `state-card-input_select`.
struct DashboardMoreInfoSelectView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity

    var body: some View {
        let presenter = context.presenter
        let options = DashboardEntityAttributes(entity).strings("options")
        HAMoreInfoBadgeRow(
            icon: presenter.icon(entityId: entity.entityId, entity: entity),
            color: presenter.color(entity: entity)
        ) {
            HAControlSelectMenu(
                label: presenter.name(entityId: entity.entityId, entity: entity),
                options: options.map { HAControlSelectOption(id: $0, label: presenter.stateName($0, of: entity)) },
                selection: Binding(
                    get: { entity.state },
                    set: { option in
                        guard let option, option != entity.state else { return }
                        context.callService(
                            domain: Domain(rawValue: entity.domain) ?? .select,
                            service: .selectOption,
                            entityId: entity.entityId,
                            data: ["option": .string(option)]
                        )
                    }
                ),
                hidesLabel: true,
                showsArrow: true,
                isDisabled: entity.state == Domain.State.unavailable.rawValue
            )
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("select.speed", "fast", [
        "friendly_name": "Speed",
        "options": ["slow", "fast", "ridiculous"],
    ]) {
        DashboardMoreInfoSelectView(entity: entity)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
