import HADashboardUIKit
import SwiftUI

/// The sheet that picks what happens when an automation or script is started while it runs
/// (`automation-mode-dialog`): the mode, each with what it means, and for the modes that count
/// runs how many they allow.
struct DashboardAutomationModeSheet: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditorStyle) private var style
    @Environment(\.dismiss) private var dismiss
    let onConfirm: (_ mode: AutomationMode, _ max: Int?) -> Void
    @State private var mode: AutomationMode
    @State private var max: HADashboardValue?

    init(config: AutomationEditorConfig, onConfirm: @escaping (_ mode: AutomationMode, _ max: Int?) -> Void) {
        self.onConfirm = onConfirm
        _mode = State(initialValue: config.mode)
        _max = State(initialValue: .number(Double(config.max ?? AutomationMode.defaultMax)))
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
            .navigationTitle(editor.changeMode)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(editor.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editor.changeMode) {
                        onConfirm(mode, mode.hasMax ? max?.intValue : nil)
                        dismiss()
                    }
                }
            }
        }
        .haSoftTopEdge()
    }

    @ViewBuilder
    private var fields: some View {
        let editor = strings.editor
        HARadioGroup(
            label: nil,
            options: AutomationMode.offered.map {
                HAChoiceOption(id: $0, label: editor.modes[$0.rawValue] ?? $0.rawValue)
            },
            selection: Binding(get: { mode }, set: { mode = $0 ?? mode })
        )
        if let description = editor.modeDescriptions[mode.rawValue] {
            HAInputHelperText(description)
        }
        if mode.hasMax {
            DashboardSelectorView(
                selector: .number(HADashboardNumberSelector(minimum: 2, mode: .box)),
                value: $max,
                label: mode == .queued ? editor.maxQueued : editor.maxParallel
            )
        }
    }
}

#Preview {
    DashboardAutomationModeSheet(
        config: AutomationEditorConfig(kind: .automation, value: ["mode": "queued", "max": 5]),
        onConfirm: { _, _ in }
    )
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
