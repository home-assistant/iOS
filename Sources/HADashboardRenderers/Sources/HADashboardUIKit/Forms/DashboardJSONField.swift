import SwiftUI

/// A field whose value only the frontend's editors draw (an action, a condition, an object…),
/// written as JSON: the frontend's YAML editor, in the notation this package reads and writes.
/// Text that does not read as JSON is kept as typed and said to be wrong, and the value is left
/// as it was.
struct DashboardJSONField: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var text: String
    @Binding private var value: HADashboardValue?
    private let label: String
    private let helper: String?
    private let isRequired: Bool
    private let isDisabled: Bool

    init(label: String, helper: String?, value: Binding<HADashboardValue?>, isRequired: Bool, isDisabled: Bool) {
        self.label = label
        self.helper = helper
        _value = value
        _text = State(initialValue: DashboardSelectorValues.json(value.wrappedValue))
        self.isRequired = isRequired
        self.isDisabled = isDisabled
    }

    var body: some View {
        let isValid = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || DashboardSelectorValues.jsonValue(text) != nil
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            HATextArea(
                label: label,
                text: Binding(
                    get: { text },
                    set: { newText in
                        text = newText
                        if newText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            value = nil
                        } else if let parsed = DashboardSelectorValues.jsonValue(newText) {
                            value = parsed
                        }
                    }
                ),
                isRequired: isRequired,
                isDisabled: isDisabled
            )
            .onChange(of: value) { value in
                // Changed from elsewhere: what was typed here already reads as the value.
                let isBlank = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                if isBlank ? value != nil : DashboardSelectorValues.jsonValue(text) != value {
                    text = DashboardSelectorValues.json(value)
                }
            }
            .haFont(.system(.body, design: .monospaced))
            if !isValid {
                HAInputHelperText(context.strings.form.invalidJSON, isError: true)
            } else if let helper {
                HAInputHelperText(helper)
            }
        }
    }
}

#Preview {
    DashboardJSONField(
        label: "Actions",
        helper: "What to do.",
        value: .constant(["action": "light.turn_on"]),
        isRequired: false,
        isDisabled: false
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
