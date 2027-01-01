import SwiftUI

/// One of the server's themes: `ha-theme-picker`.
struct DashboardThemeField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let includesDefault: Bool

    var body: some View {
        let words = context.strings.form.words
        let names = context.themes.themes.keys.filter { $0 != DashboardThemes.defaultName }.sorted {
            $0.localizedStandardCompare($1) == .orderedAscending
        }
        let own = HAPickerItem(id: DashboardThemes.defaultName, primary: "Home Assistant", icon: .paletteIcon)
        HAPickerField(
            label: request.label,
            value: request.value?.stringValue,
            items: (includesDefault ? [own] : [])
                + names.map { HAPickerItem(id: $0, primary: $0, icon: .paletteIcon) },
            helper: request.helper,
            placeholder: words.text("ui.components.theme-picker.no_theme"),
            isRequired: request.isRequired,
            isDisabled: request.isDisabled,
            onChange: { request.$value.wrappedValue = $0.map(HADashboardValue.string) }
        )
    }
}

#Preview {
    DashboardThemeField(
        request: DashboardSelectorRequest(
            selector: .theme(includeDefault: true),
            value: .constant(nil),
            label: "Theme"
        ),
        includesDefault: true
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
