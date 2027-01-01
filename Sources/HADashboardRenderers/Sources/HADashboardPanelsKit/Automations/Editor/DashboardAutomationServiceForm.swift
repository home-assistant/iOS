import HADashboardUIKit
import SwiftUI

/// The form of an action to perform (`ha-service-control`): the action, picked from the server's,
/// what it acts on when it takes a target, its data with a control for each field the action
/// describes, and the variable its answer is kept in when it answers. Data the action does not
/// describe, and an action the server does not know (a template, for one), are edited as YAML.
struct DashboardAutomationServiceForm<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.haComponentStyle) private var style
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    @Binding var value: HADashboardValue
    let isReadOnly: Bool
    /// Whether what the action answers can be kept, which only a script does.
    var keepsResponse = true
    @State private var actions: [ServerAction] = []
    @State private var descriptions: [String: AutomationServiceDescription] = [:]
    @State private var picksAction = false

    private var actionId: String {
        value["action"]?.stringValue ?? ""
    }

    var body: some View {
        let serverWords = context.automationWords
        let description = descriptions[actionId].map(serverWords.translated)
        let name = serverWords.actionName(actionId, domainName: context.presenter.integrationName)
            ?? description?.name
            ?? (
                actionId.isEmpty
                    ? strings.elements.fieldLabel(kind: .action, type: "service", field: "action")
                    : actionId
            )
        if style == .platformRow {
            // On the fields together, each of their rows would present the picker and load.
            loading(platformActionRow(name))
            fields(description)
        } else {
            loading(VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HAGroupedList {
                    HAListItemButton(
                        headline: name,
                        supportingText: actionId.isEmpty ? nil : actionId,
                        isDisabled: isReadOnly
                    ) {
                        picksAction = true
                    }
                }
                fields(description)
            })
        }
    }

    private func platformActionRow(_ name: String) -> some View {
        Button {
            picksAction = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(name)
                        .foregroundStyle(Color.primary)
                    if !actionId.isEmpty, actionId != name {
                        Text(actionId)
                            .font(.footnote)
                            .foregroundStyle(Color.secondary)
                    }
                }
                Spacer()
                Image(systemSymbol: .chevronUpChevronDown)
                    .font(.footnote)
                    .foregroundStyle(Color.secondary)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .disabled(isReadOnly)
    }

    @ViewBuilder
    private func fields(_ description: AutomationServiceDescription?) -> some View {
        let words = strings.elements
        if let text = description?.description {
            HAInputHelperText(text)
        }
        if description?.target != nil || value["target"] != nil {
            DashboardSelectorView(
                selector: HADashboardSelector(["target": description?.target ?? .object([:])]) ?? .template,
                value: DashboardAutomationBindings.field($value, "target"),
                label: words.fieldLabel(kind: .action, type: "service", field: "target"),
                isDisabled: isReadOnly
            )
        }
        data(description)
        if keepsResponse, description?.returnsResponse == true || value["response_variable"] != nil {
            DashboardSelectorView(
                selector: AutomationElementForm.identifierSelector,
                value: DashboardAutomationBindings.field($value, "response_variable"),
                label: words.fieldLabel(kind: .action, type: "service", field: "response_variable"),
                helper: description?.responseIsOptional == true ? words.responseVariableHelp : nil,
                isRequired: description?.returnsResponse == true && description?.responseIsOptional == false,
                isDisabled: isReadOnly
            )
        }
    }

    /// Reads the server's actions, and presents the picker of them.
    private func loading(_ content: some View) -> some View {
        content.sheet(isPresented: $picksAction) {
            DashboardActionPicker(actions: actions.map { action in
                context.automationWords.translated(action, domainName: context.presenter.integrationName)
            }) { action in
                pick(action)
                picksAction = false
            }
        }
        .task {
            if case let .success(answer) = await host.system(.actions) {
                actions = ServerAction.actions(in: answer)
                descriptions = AutomationServiceDescription.actions(in: answer)
            }
            await DashboardAutomationWordsLoader.load(from: host)
        }
    }

    /// The data's fields when the action describes every key written; the data as YAML otherwise.
    @ViewBuilder
    private func data(_ description: AutomationServiceDescription?) -> some View {
        let written = value["data"]?.objectValue ?? [:]
        let known = Set(description?.fields.map(\.name) ?? [])
        if let description, value["data"] == nil || value["data"]?.objectValue != nil,
           known.isSuperset(of: written.keys) {
            if !description.fields.isEmpty {
                DashboardFormView(
                    fields: description.fields,
                    data: Binding(
                        get: { value["data"]?.objectValue ?? [:] },
                        set: { DashboardAutomationBindings.field($value, "data").wrappedValue = .object($0) }
                    ),
                    isDisabled: isReadOnly,
                    label: { field, _ in description.fieldNames[field.name] ?? field.name },
                    helper: { field, _ in description.fieldDescriptions[field.name] }
                )
            }
        } else {
            DashboardAutomationYAMLField(
                label: strings.elements.fieldLabel(kind: .action, type: "service", field: "data"),
                value: DashboardAutomationBindings.object($value, "data"),
                isDisabled: isReadOnly
            )
        }
    }

    /// Another action keeps the target when it takes one, and starts with no data.
    private func pick(_ action: ServerAction) {
        var fields = value.objectValue ?? [:]
        fields["action"] = .string(action.id)
        fields["data"] = .object([:])
        if !action.acceptsTarget {
            fields["target"] = nil
        }
        value = .object(fields)
    }
}

#Preview {
    ScrollView {
        DashboardAutomationServiceForm(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            value: .constant([
                "action": "light.turn_on", "target": ["entity_id": "light.ceiling"], "data": ["brightness_pct": 60],
            ]),
            isReadOnly: false
        )
        .padding()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
