import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The kinds of entities a section is filled with (`ha-entity-types-picker`): domains, or single
/// device classes of them. A domain that is picked takes the place of its device classes.
struct DashboardConfigEntityTypesField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest

    var body: some View {
        let picked = (request.value?.stringArrayValue ?? []).map(DashboardEntityType.init(key:))
        let offered = DashboardEntityTypeOptions(context: context).offered(beside: picked)
        let names = DashboardEntityTypeNames(context: context).names(picked + offered)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HAMultiPickerField(
                label: request.label,
                values: picked.map(\.key),
                items: (picked + offered).map { type in
                    HAPickerItem(
                        id: type.key,
                        primary: names[type] ?? type.key,
                        secondary: type.deviceClass == nil
                            ? nil
                            : DashboardEntityTypeNames(context: context).name(DashboardEntityType(domain: type.domain)),
                        searchTerms: [type.key]
                    )
                },
                helper: request.helper,
                isDisabled: request.isDisabled
            ) { keys in
                let types = DashboardEntityTypeOptions.reduced(keys.map(DashboardEntityType.init(key:)))
                request.$value.wrappedValue = types.isEmpty ? nil : HADashboardValue(types.map(\.key))
            }
            if picked.isEmpty, offered.isEmpty {
                HAInputHelperText(context.strings.form.words.text("ui.components.entity-type-picker.no_types"))
            }
        }
    }
}

#Preview {
    DashboardConfigEntityTypesField(request: DashboardSelectorRequest(
        selector: .unknown(type: "dashboard_entity_types", options: [:]),
        value: .constant(["light"]),
        label: "Entity types"
    ))
    .padding()
    .dashboardConfigPreview([:])
}
