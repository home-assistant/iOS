import SwiftUI

/// A color of the frontend's by its name, or one the user writes: `ha-color-picker`. The default is
/// said beside its name, and picking it leaves the option unset.
struct DashboardColorField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let options: HADashboardValue

    var body: some View {
        let words = context.strings.form.words
        let defaultColor = options["default_color"]?.stringValue
        let picked = request.value?.stringValue ?? defaultColor
        HAPickerField(
            label: request.label,
            value: picked,
            items: items(picked: picked, defaultColor: defaultColor, words: words),
            helper: request.helper,
            allowsCustomValue: true,
            isRequired: request.isRequired,
            // There is nothing to clear while the default stands.
            isClearable: request.value != nil,
            isDisabled: request.isDisabled,
            onChange: { request.$value.wrappedValue = $0 == defaultColor ? nil : $0.map(HADashboardValue.string) }
        )
    }

    private func items(
        picked: String?,
        defaultColor: String?,
        words: DashboardFrontendWords
    ) -> [HAPickerItem] {
        var items: [HAPickerItem] = []
        if options["include_none"]?.boolValue == true {
            items.append(HAPickerItem(
                id: "none",
                primary: words.text("ui.components.color-picker.none"),
                icon: .invertColorsOffIcon
            ))
        }
        if options["include_state"]?.boolValue == true {
            items.append(HAPickerItem(
                id: "state",
                primary: words.text("ui.components.color-picker.state"),
                icon: .paletteIcon
            ))
        }
        items += (options["extra_options"]?.arrayValue ?? []).compactMap { option in
            option["value"]?.stringValue.map { value in
                HAPickerItem(
                    id: value,
                    primary: option["label"]?.stringValue ?? value,
                    icon: option["icon"]?.stringValue
                        .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .paletteIcon) },
                    color: DashboardColor.color(named: option["display_color"]?.stringValue)
                )
            }
        }
        items += DashboardColorName.allCases.filter { $0 != .unknown }.map { color in
            HAPickerItem(
                id: color.rawValue,
                primary: words.text("ui.components.color-picker.colors.\(color.rawValue)"),
                color: DashboardColor.color(named: color.rawValue)
            )
        }
        if let picked, !picked.isEmpty, !items.contains(where: { $0.id == picked }) {
            items.append(HAPickerItem(id: picked, primary: picked, color: DashboardColor.color(named: picked)))
        }
        return items.map { item in
            guard item.id == defaultColor else {
                return item
            }
            return HAPickerItem(
                id: item.id,
                primary: "\(item.primary) (\(words.text("ui.components.color-picker.default")))",
                icon: item.icon,
                color: item.color
            )
        }
    }
}

#Preview {
    DashboardColorField(
        request: DashboardSelectorRequest(
            selector: .uiColor(options: ["include_state": true]),
            value: .constant("deep-orange"),
            label: "Color"
        ),
        options: ["include_state": true, "default_color": "state"]
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
