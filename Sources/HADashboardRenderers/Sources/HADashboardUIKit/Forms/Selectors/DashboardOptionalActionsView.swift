import SwiftUI

/// The interactions of a card that are there only once the user asks for them:
/// `ha-form-optional_actions`. Those that are set, then a menu that adds one of the others.
struct DashboardOptionalActionsView<Content: View>: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var added: Set<String> = []
    let fields: [HADashboardFormField]
    let data: [String: HADashboardValue]
    let isDisabled: Bool
    let label: (HADashboardFormField) -> String
    let content: ([HADashboardFormField]) -> Content

    private func isShown(_ field: HADashboardFormField) -> Bool {
        data[field.name] != nil || added.contains(field.name)
    }

    var body: some View {
        let shown = fields.filter(isShown)
        let hidden = fields.filter { !isShown($0) }
        DashboardFieldStack(spacing: DesignSystem.Spaces.three) {
            if !shown.isEmpty {
                content(shown)
            }
            if !hidden.isEmpty {
                Menu {
                    ForEach(hidden, id: \.name) { field in
                        Button(label(field)) {
                            added.insert(field.name)
                        }
                    }
                } label: {
                    Text(context.strings.form.words.text("ui.components.form-optional-actions.add"))
                }
                .buttonStyle(.haCompact(appearance: .plain))
                .disabled(isDisabled)
            }
        }
    }
}

#Preview {
    DashboardOptionalActionsView(
        fields: HADashboardFormField.fields([
            ["name": "hold_action", "selector": ["ui_action": [:]]],
            ["name": "double_tap_action", "selector": ["ui_action": [:]]],
        ]),
        data: ["hold_action": ["action": "none"]],
        isDisabled: false,
        label: { $0.name },
        content: { fields in Text(fields.map(\.name).joined(separator: ", ")) }
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
