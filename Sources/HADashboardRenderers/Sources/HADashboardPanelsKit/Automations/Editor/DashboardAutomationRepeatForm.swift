import HADashboardUIKit
import SwiftUI

/// The form of a repeat action (`ha-automation-action-repeat`): how it repeats (a number of
/// times, while or until conditions hold, for each item of a list), what that takes, and the
/// actions it repeats.
struct DashboardAutomationRepeatForm<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @ObservedObject var host: Host
    @Binding var value: HADashboardValue
    let isReadOnly: Bool

    private var options: Binding<HADashboardValue> {
        DashboardAutomationBindings.object($value, "repeat")
    }

    private var type: AutomationRepeatType {
        AutomationRepeatType(options: options.wrappedValue)
    }

    var body: some View {
        let words = strings.elements
        let type = type
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            HASelect(
                label: words.fieldLabel(kind: .action, type: "repeat", field: "type"),
                options: AutomationRepeatType.allCases.map {
                    HASelectOption(id: $0, title: words.optionLabels["repeat.\($0.rawValue)"] ?? $0.rawValue)
                },
                selection: Binding(get: { type }, set: change)
            )
            .disabled(isReadOnly)
            switch type {
            case .while, .until:
                DashboardAutomationElementList(
                    host: host,
                    title: words.repeatConditions,
                    kind: .condition,
                    elements: DashboardAutomationBindings.list(options, type.rawValue),
                    isReadOnly: isReadOnly
                )
            case .forEach:
                DashboardAutomationYAMLField(
                    label: words.fieldLabel(kind: .action, type: "repeat", field: "for_each"),
                    value: DashboardAutomationBindings.object(options, "for_each"),
                    isDisabled: isReadOnly
                )
            case .count:
                DashboardSelectorView(
                    selector: .text(HADashboardTextSelector()),
                    value: DashboardAutomationBindings.field(options, "count"),
                    label: words.fieldLabel(kind: .action, type: "repeat", field: "count"),
                    isRequired: true,
                    isDisabled: isReadOnly
                )
            }
            DashboardAutomationElementList(
                host: host,
                title: words.repeatSequence,
                kind: .action,
                elements: DashboardAutomationBindings.list(options, "sequence"),
                isReadOnly: isReadOnly
            )
        }
    }

    /// Another way to repeat keeps the actions, and starts with what the frontend's editor does.
    private func change(to newType: AutomationRepeatType) {
        var written = options.wrappedValue.objectValue ?? [:]
        for type in AutomationRepeatType.allCases {
            written[type.rawValue] = nil
        }
        written[newType.rawValue] = newType.initialValue
        options.wrappedValue = .object(written)
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            DashboardAutomationRepeatForm(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                value: .constant(["repeat": ["count": 3, "sequence": [["delay": "00:00:05"]]]]),
                isReadOnly: false
            )
            .padding()
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
