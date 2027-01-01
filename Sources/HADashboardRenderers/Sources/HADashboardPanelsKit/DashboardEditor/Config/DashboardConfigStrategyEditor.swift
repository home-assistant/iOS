import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What an automatic section is filled with (`hui-section-strategy-element-editor`): the form of its
/// strategy, or its YAML when the strategy has none here.
struct DashboardConfigStrategyEditor: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @StateObject private var model: DashboardConfigEditorModel
    @Binding private var strategy: HADashboardValue

    /// - Parameter value: the section.
    init(value: Binding<HADashboardValue>, context: DashboardContext) {
        let strategy = DashboardAutomationBindings.object(value, "strategy")
        _strategy = strategy
        _model = StateObject(wrappedValue: DashboardConfigEditorModel(
            kind: .sectionStrategy,
            value: strategy.wrappedValue,
            context: context
        ))
    }

    var body: some View {
        DashboardConfigEditorContent(model: model, value: $strategy, isRoot: false)
            .onChange(of: strategy) { changed in
                model.valueChanged(changed)
            }
            .onChange(of: model.yamlProblem) { problem in
                editing.hasProblem = problem != nil
            }
            .onDisappear {
                // What could not be read goes with its tab.
                editing.hasProblem = false
            }
    }
}

#Preview {
    ScrollView {
        DashboardConfigStrategyEditor(
            value: .constant(["strategy": ["type": "entities", "entity_types": ["light"]]]),
            context: DashboardPanelsPreviewFixtures.context
        )
        .padding()
    }
    .dashboardConfigPreview([:])
}
