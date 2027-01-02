import HADashboardUIKit
import SwiftUI

/// A value edited as YAML: what the editors show for what they have no form for, and their "Edit
/// in YAML". Text that does not read as YAML is kept as typed and said to be wrong, and the value
/// is left as it was, so nothing half-written is ever saved.
struct DashboardAutomationYAMLField: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Binding private var value: HADashboardValue
    @State private var text: String
    private let label: String
    private let isDisabled: Bool

    init(label: String, value: Binding<HADashboardValue>, isDisabled: Bool = false) {
        self.label = label
        _value = value
        _text = State(initialValue: AutomationYAML.string(from: value.wrappedValue))
        self.isDisabled = isDisabled
    }

    var body: some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            HATextArea(
                label: label,
                text: Binding(
                    get: { text },
                    set: { newText in
                        text = newText
                        if let parsed = AutomationYAML.value(from: newText) {
                            value = parsed
                        }
                    }
                ),
                isDisabled: isDisabled
            )
            .haFont(.system(.body, design: .monospaced))
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            if AutomationYAML.value(from: text) == nil {
                HAInputHelperText(strings.editor.invalidYAML, isError: true)
            }
        }
    }
}

#Preview {
    DashboardAutomationYAMLField(
        label: "Trigger",
        value: .constant(["trigger": "light.turned_on", "target": ["entity_id": "light.ceiling"]])
    )
    .padding()
}
