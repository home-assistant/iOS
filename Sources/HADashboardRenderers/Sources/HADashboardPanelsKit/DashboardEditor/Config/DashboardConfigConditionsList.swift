import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Conditions that must all hold (`ha-card-conditions-editor`), each with whether it holds now, opened
/// on a page of its own.
struct DashboardConfigConditionsList: View {
    @Environment(\.dashboardAutomationsStrings) private var automations
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    var title: String?
    @Binding var values: [HADashboardValue]
    /// The entity a condition that names none is about.
    let entityId: String?
    /// Whether the conditions pick entities instead of being about one, so that none of them holds or
    /// not by itself.
    let isFilter: Bool
    @ObservedObject var states: DashboardStateStore

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        let summary = DashboardConditionSummary(
            context: context,
            elements: automations.elements,
            entityId: entityId
        )
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            DashboardConfigItemList(
                title: title,
                items: values.map { item($0, summary) },
                values: $values,
                removeLabel: words.text("ui.common.delete"),
                actions: [.duplicate, .copy, .cut],
                onCopy: { editing.clipboard.copy(condition: $0) }
            ) { index in
                AnyView(DashboardConfigEditorPage(
                    kind: .condition,
                    value: DashboardAutomationBindings.element($values, at: index),
                    title: name(values[index]),
                    context: context,
                    surroundings: surroundings
                ))
            }
            DashboardConfigAddMenu(
                title: words.text("condition-editor.add"),
                options: DashboardConditionType.offered(isFilter: isFilter).map {
                    DashboardConfigAddOption(
                        id: $0.rawValue,
                        title: $0.label(words),
                        value: $0.stub(entityId: entityId, isFilter: isFilter)
                    )
                },
                pasted: pasted
            ) {
                values.append($0)
            }
        }
    }

    private var surroundings: [String: HADashboardValue] {
        var surroundings: [String: HADashboardValue] = [:]
        surroundings["entity"] = entityId.map(HADashboardValue.string)
        surroundings[DashboardConditionConversion.filterKey] = isFilter ? true : nil
        return surroundings
    }

    private var pasted: DashboardConfigAddOption? {
        guard let copied = editing.clipboard.condition,
              !isFilter || DashboardConditionConversion.canFilter(copied) else {
            return nil
        }
        return DashboardConfigAddOption(id: "paste", title: words.text("edit_card.paste_condition"), value: copied)
    }

    private func name(_ condition: HADashboardValue) -> String {
        let type = DashboardConditionType(condition)
        return type == .unknown ? condition["condition"]?.stringValue ?? "" : type.label(words)
    }

    private func item(_ condition: HADashboardValue, _ summary: DashboardConditionSummary) -> DashboardConfigItem {
        let icon = MaterialDesignIcons(
            serversideValueNamed: DashboardConditionType(condition).icon,
            fallback: .helpCircleIcon
        )
        let text = summary.text(condition, isFilter: isFilter)
        guard !isFilter else {
            return DashboardConfigItem(title: name(condition), subtitle: text, icon: icon)
        }
        let state = DashboardConditionState(
            condition,
            in: context.conditionContext(viewColumns: nil, entityId: entityId)
        )
        return DashboardConfigItem(
            title: name(condition),
            subtitle: [text, words.text("condition-editor.live_test_state.\(state.rawValue)")].joined(separator: "\n"),
            icon: icon,
            isProblem: state == .invalid
        )
    }
}

#Preview {
    NavigationStack {
        DashboardConfigConditionsList(
            title: "Conditions",
            values: .constant(DashboardConfigPreviewCards.conditional["conditions"]?.arrayValue ?? []),
            entityId: nil,
            isFilter: false,
            states: DashboardPanelsPreviewFixtures.context.states
        )
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.conditional)
}
