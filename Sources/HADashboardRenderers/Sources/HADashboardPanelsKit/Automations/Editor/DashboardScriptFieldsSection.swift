import HADashboardUIKit
import SwiftUI

/// The fields a script takes when it is run, as its editor lists them (`ha-script-fields`): each
/// folds open onto its key, name, description, whether it is required, and its selector written
/// as YAML.
struct DashboardScriptFieldsSection: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.haComponentStyle) private var style
    @Binding var fields: [ScriptField]
    let isReadOnly: Bool

    var body: some View {
        if style == .platformRow {
            Section(strings.editor.fieldsHeader) {
                rows
                if !isReadOnly {
                    addButton
                }
            }
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                HASectionTitle(strings.editor.fieldsHeader)
                rows
                if !isReadOnly {
                    addButton
                        .buttonStyle(.secondaryButton)
                }
            }
        }
    }

    private var addButton: some View {
        Button(strings.editor.addField) {
            add()
        }
    }

    @ViewBuilder
    private var rows: some View {
        let editor = strings.editor
        ForEach(fields) { field in
            HAFormExpandable(title: field.name ?? field.key, description: field.description) {
                DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
                    DashboardScriptFieldKeyInput(label: editor.fieldKey, key: field.key, isDisabled: isReadOnly) {
                        rename(field, to: $0)
                    }
                    HAInput(
                        label: editor.fieldName,
                        text: text(field, \.name),
                        keepsCase: true,
                        isDisabled: isReadOnly
                    )
                    HAInput(
                        label: editor.fieldDescription,
                        text: text(field, \.description),
                        keepsCase: true,
                        isDisabled: isReadOnly
                    )
                    HASwitchField(
                        label: editor.fieldRequired,
                        isOn: Binding(
                            get: { field.isRequired },
                            set: { newValue in update(field) { $0.isRequired = newValue } }
                        ),
                        isDisabled: isReadOnly
                    )
                    DashboardAutomationYAMLField(
                        label: editor.fieldSelector,
                        value: Binding(
                            get: { field.selector ?? .null },
                            set: { newValue in update(field) { $0.selector = newValue.isNull ? nil : newValue } }
                        ),
                        isDisabled: isReadOnly
                    )
                    if !isReadOnly {
                        Button(editor.delete, role: .destructive) {
                            fields.removeAll { $0.key == field.key }
                        }
                    }
                }
            }
        }
    }

    private func text(_ field: ScriptField, _ keyPath: WritableKeyPath<ScriptField, String?>) -> Binding<String> {
        Binding(
            get: { field[keyPath: keyPath] ?? "" },
            set: { newValue in update(field) { $0[keyPath: keyPath] = newValue } }
        )
    }

    private func update(_ field: ScriptField, _ change: (inout ScriptField) -> Void) {
        guard let index = fields.firstIndex(where: { $0.key == field.key }) else {
            return
        }
        change(&fields[index])
    }

    /// A key no other field has, and that is not empty, replaces the field's.
    private func rename(_ field: ScriptField, to key: String) {
        guard !key.isEmpty, !fields.contains(where: { $0.key == key }) else {
            return
        }
        update(field) { $0.key = key }
    }

    /// A new field under the first free key: `field`, `field_2`…, as the frontend names one.
    private func add() {
        var key = "field"
        var suffix = 2
        while fields.contains(where: { $0.key == key }) {
            key = "field_\(suffix)"
            suffix += 1
        }
        fields.append(ScriptField(key: key))
    }
}

#Preview {
    ScrollView {
        DashboardScriptFieldsSection(
            fields: .constant([ScriptField(key: "message", value: ["name": "Message", "selector": ["text": .null]])]),
            isReadOnly: false
        )
        .padding()
    }
}
