import SwiftUI

/// Whether a clock counts to 12 or to 24: `ha-clock-time-format-picker`.
struct DashboardClockTimeFormatField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest

    private static let auto = "auto"
    private static let formats = ["language", "system", "12", "24"]

    var body: some View {
        let words = context.strings.form.words
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            HASelect(
                label: request.markedLabel,
                options: [HASelectOption(
                    id: Self.auto,
                    title: words.text("ui.components.clock-time-format-picker.auto")
                )] + Self.formats.map {
                    HASelectOption(id: $0, title: words.text("ui.components.clock-time-format-picker.formats.\($0)"))
                },
                selection: Binding(
                    get: { request.value?.stringValue ?? Self.auto },
                    set: { request.$value.wrappedValue = $0 == Self.auto ? nil : .string($0) }
                )
            )
            .disabled(request.isDisabled)
            if let helper = request.helper {
                HAInputHelperText(helper)
            }
        }
    }
}

#Preview {
    DashboardClockTimeFormatField(request: DashboardSelectorRequest(
        selector: .uiClockTimeFormat,
        value: .constant("24"),
        label: "Time format"
    ))
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
