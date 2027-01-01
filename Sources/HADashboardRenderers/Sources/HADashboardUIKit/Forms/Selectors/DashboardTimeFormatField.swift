import SwiftUI

/// How a moment is written: `ha-time-format-picker`. A format, and once one is picked, whether it
/// is written short or long.
struct DashboardTimeFormatField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let isDateOnly: Bool

    private static let auto = "auto"
    private static let formats = ["relative", "total", "date", "time", "datetime"]
    private static let dateFormats = ["relative", "date"]
    private static let styles = ["short", "long"]

    private var format: String? {
        request.value?.stringValue ?? request.value?["type"]?.stringValue
    }

    var body: some View {
        let words = context.strings.form.words
        let formats = isDateOnly ? Self.dateFormats : Self.formats
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
                HASelect(
                    label: request.markedLabel,
                    options: [HASelectOption(id: Self.auto, title: words.text("ui.common.auto"))]
                        + formats.map {
                            HASelectOption(id: $0, title: words.text("ui.components.time-format-picker.formats.\($0)"))
                        },
                    selection: Binding(
                        get: { format ?? Self.auto },
                        set: { write(format: $0, style: request.value?["style"]?.stringValue) }
                    )
                )
                if let helper = request.helper {
                    HAInputHelperText(helper)
                }
            }
            if let format {
                HASelect(
                    label: words.text("ui.components.time-format-picker.style"),
                    options: [HASelectOption(id: Self.auto, title: words.text("ui.common.auto"))]
                        + Self.styles.map {
                            HASelectOption(id: $0, title: words.text("ui.components.time-format-picker.styles.\($0)"))
                        },
                    selection: Binding(
                        get: { request.value?["style"]?.stringValue ?? Self.auto },
                        set: { write(format: format, style: $0) }
                    )
                )
            }
        }
        .disabled(request.isDisabled)
    }

    private func write(format: String, style: String?) {
        guard format != Self.auto else {
            request.$value.wrappedValue = nil
            return
        }
        guard let style, style != Self.auto else {
            request.$value.wrappedValue = .string(format)
            return
        }
        request.$value.wrappedValue = ["type": .string(format), "style": .string(style)]
    }
}

#Preview {
    DashboardTimeFormatField(
        request: DashboardSelectorRequest(
            selector: .uiTimeFormat(dateOnly: false),
            value: .constant(["type": "datetime", "style": "short"]),
            label: "Time format"
        ),
        isDateOnly: false
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
