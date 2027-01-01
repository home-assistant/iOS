import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The configuration as YAML, and why it has to be when no visual editor can show it: the type has
/// none (a custom card), or the configuration says something in a way the editor does not know.
struct DashboardConfigYAMLEditor: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardConfigEditorModel
    @Binding var value: HADashboardValue
    let problem: DashboardConfigFormProblem?

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            if let problem, problem.reason != .missingType {
                HAAlertView(
                    title: context.strings.form.words.text("ui.errors.config.visual_editor_not_supported"),
                    alertType: isUnknownType(problem) ? .info : .warning
                ) {
                    Text([
                        problem.text(context.strings.form.words),
                        context.strings.form.words.text("ui.errors.config.edit_in_yaml_supported"),
                    ].joined(separator: "\n"))
                }
            }
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                HATextArea(
                    label: editing.strings.configuration,
                    text: Binding(get: { model.yaml }, set: write),
                    placeholder: model.kind == .card ? "type: tile\nentity: light.living_room" : nil
                )
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                if let yamlProblem = model.yamlProblem {
                    HAInputHelperText(message(yamlProblem), isError: true)
                }
            }
        }
    }

    private func isUnknownType(_ problem: DashboardConfigFormProblem) -> Bool {
        if case .noEditor = problem.reason {
            return true
        }
        return false
    }

    private func write(_ text: String) {
        if let written = model.edit(yaml: text) {
            value = written
        }
    }

    private func message(_ problem: DashboardEditorYAMLProblem) -> String {
        switch problem {
        case .invalid: editing.strings.invalidYAML
        case .missingType: editing.strings.typeRequired
        }
    }
}

#Preview {
    DashboardConfigYAMLEditor(
        model: DashboardConfigEditorModel(
            kind: .card,
            value: DashboardConfigPreviewCards.custom,
            context: DashboardPanelsPreviewFixtures.context
        ),
        value: .constant(DashboardConfigPreviewCards.custom),
        problem: DashboardConfigFormProblem(.noEditor(type: "custom:mine"))
    )
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.custom)
}
