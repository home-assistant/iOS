import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The buttons of an area's controls, in their order (`ha-area-controls-picker`): a kind of entity of
/// the area, or one entity of it.
struct DashboardConfigAreaControlsField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest

    var body: some View {
        let original = request.list.wrappedValue
        HAMultiPickerField(
            label: request.label,
            values: original.compactMap(Self.id),
            items: items,
            helper: request.helper,
            allowsReordering: true,
            isDisabled: request.isDisabled
        ) { ids in
            request.$value.wrappedValue = .array(ids.map { id in
                original.first { Self.id($0) == id }
                    ?? (id.contains(".") ? ["entity_id": .string(id)] : .string(id))
            })
        }
    }

    private static func id(_ control: HADashboardValue) -> String? {
        control["entity_id"]?.stringValue ?? control.stringValue
    }

    private var items: [HAPickerItem] {
        let words = context.strings.form.words
        let controls = "features.types.area-controls"
        guard let areaId = request.fieldContext["area_id"]?.stringValue else {
            return []
        }
        let choices = DashboardAreaControlChoices(
            areaId: areaId,
            excluding: request.fieldContext["exclude_entities"]?.stringArrayValue,
            context: context
        )
        return choices.domains.map {
            HAPickerItem(
                id: $0.rawValue,
                primary: words.text("\(controls).controls_options.\($0.rawValue)"),
                section: words.text("\(controls).sections.domain")
            )
        } + choices.entityIds.map { entityId in
            HAPickerItem(
                id: entityId,
                primary: context.entityName(entityId),
                secondary: entityId,
                icon: context.presenter.icon(entityId: entityId, entity: context.states.entity(entityId)),
                section: words.text("\(controls).sections.entity")
            )
        }
    }
}

#Preview {
    DashboardConfigAreaControlsField(request: DashboardSelectorRequest(
        selector: .unknown(type: "dashboard_area_controls", options: [:]),
        value: .constant(["light"]),
        label: "Controls",
        fieldContext: ["area_id": "living_room"]
    ))
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
