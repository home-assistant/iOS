import HADashboardUIKit
import SwiftUI

/// The sheet that names an automation or a script (`automation-save-dialog`): its name, its
/// description, and a script's icon. Saving a new one without a name asks here first.
struct DashboardAutomationRenameSheet: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditorStyle) private var style
    @Environment(\.dismiss) private var dismiss
    let kind: ConfigAutomationKind
    /// What the confirming button says: renaming, or saving.
    let confirmTitle: String
    let onConfirm: (_ alias: String, _ description: String, _ icon: String?) -> Void
    @State private var alias: String
    @State private var description: String
    @State private var icon: String?

    /// - Parameter defaultName: the name one that has none yet starts with, as the frontend's
    ///   dialog does: "New automation", "New script".
    init(
        config: AutomationEditorConfig,
        defaultName: String,
        confirmTitle: String,
        onConfirm: @escaping (_ alias: String, _ description: String, _ icon: String?) -> Void
    ) {
        self.kind = config.kind
        self.confirmTitle = confirmTitle
        self.onConfirm = onConfirm
        _alias = State(initialValue: config.nameToSave(default: defaultName))
        _description = State(initialValue: config.description ?? "")
        _icon = State(initialValue: config.icon)
    }

    var body: some View {
        let editor = strings.editor
        NavigationStack {
            Group {
                switch style {
                case .platform:
                    Form { fields }
                        .dashboardAutomationForm()
                case .homeAssistant:
                    ScrollView {
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) { fields }
                            .padding(DesignSystem.Spaces.two)
                    }
                    .haFormGround()
                }
            }
            .navigationTitle(alias.isEmpty ? (kind == .script ? editor.newScript : editor.newAutomation) : alias)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(editor.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(confirmTitle) {
                        onConfirm(alias.trimmingCharacters(in: .whitespaces), description, icon)
                        dismiss()
                    }
                    .disabled(alias.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .haSoftTopEdge()
    }

    @ViewBuilder
    private var fields: some View {
        let editor = strings.editor
        HAInput(label: editor.alias, text: $alias, isRequired: true, keepsCase: true)
        if kind == .script {
            HAIconPicker(label: editor.icon, value: icon, onChange: { icon = $0 })
        }
        HATextArea(
            label: editor.descriptionLabel,
            text: $description,
            placeholder: editor.descriptionPlaceholder
        )
    }
}

#Preview {
    DashboardAutomationRenameSheet(
        config: AutomationEditorConfig(kind: .automation, value: DashboardEditorPreviewFixtures.morningLights),
        defaultName: "New automation",
        confirmTitle: "Rename",
        onConfirm: { _, _, _ in }
    )
}
