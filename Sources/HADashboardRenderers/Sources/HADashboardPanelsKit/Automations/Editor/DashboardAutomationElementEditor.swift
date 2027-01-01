import HADashboardUIKit
import SwiftUI

/// The editor of one trigger, condition or action, in the inspector or opened from its row (the
/// frontend's sidebar for a row): the form of its type, or its YAML when it has none or the user
/// asks for it, and what every row has: a name, and for a trigger its id, for an action whether an
/// error stops the ones after it. The bar's menu runs an action or tests a condition, switches to
/// YAML, disables and deletes.
struct DashboardAutomationElementEditor<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditorStyle) private var style
    @Environment(\.dashboardAutomationColumn) private var column
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let kind: AutomationElementKind
    @Binding var value: HADashboardValue
    let isReadOnly: Bool
    let onDelete: () -> Void
    /// Closes the inspector it is the first screen of; `nil` where it was opened from another block.
    var onClose: (() -> Void)?
    @State private var showsYAML = false
    @State private var outcome: Outcome?

    private struct Outcome: Equatable {
        let message: String
        let isError: Bool
    }

    private var element: AutomationElement {
        AutomationElement(kind: kind, value: value)
    }

    var body: some View {
        let element = element
        if let column {
            // A title or a button in a bar would go to the page's.
            VStack(spacing: 0) {
                DashboardAutomationColumnHeader(title: typeName(element), onClose: onClose, onBack: column.back) {
                    menu(element)
                }
                form(element)
            }
            .background {
                // The header stands on what the form below it does.
                if style == .platform {
                    Color(uiColor: .systemGroupedBackground)
                        .ignoresSafeArea()
                }
            }
        } else {
            form(element)
                .navigationTitle(typeName(element))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if let onClose {
                        ToolbarItem(placement: .cancellationAction) {
                            CloseButton(alternativeAction: onClose)
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            menu(element)
                        } label: {
                            Image(systemSymbol: .ellipsisCircle)
                        }
                    }
                }
        }
    }

    @ViewBuilder
    private func form(_ element: AutomationElement) -> some View {
        switch style {
        case .platform:
            Form { fields(element) }
                .dashboardAutomationForm()
        case .homeAssistant:
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) { fields(element) }
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            .haFormGround()
        }
    }

    @ViewBuilder
    private func fields(_ element: AutomationElement) -> some View {
        if let outcome {
            HAAlertView(outcome.message, alertType: outcome.isError ? .error : .success)
        }
        if !element.isEnabled {
            HAAlertView(strings.editor.disabled, alertType: .info)
        }
        if showsYAML || (!element.hasForm && !isPlatform(element)) {
            if !element.hasForm, !isPlatform(element) {
                HAAlertView(unsupported(element), alertType: .info)
            }
            DashboardAutomationYAMLField(label: typeName(element), value: $value, isDisabled: isReadOnly)
        } else {
            if isPlatform(element) {
                DashboardAutomationPlatformForm(host: host, kind: kind, value: $value, isReadOnly: isReadOnly)
            } else {
                DashboardAutomationElementForm(host: host, kind: kind, value: $value, isReadOnly: isReadOnly)
            }
            switch style {
            case .platform:
                Section { rowOptions(element) }
            case .homeAssistant:
                Divider()
                rowOptions(element)
            }
        }
    }

    /// Whether the element is an integration's own trigger or condition, which has the form the
    /// server describes.
    private func isPlatform(_ element: AutomationElement) -> Bool {
        (kind == .trigger && element.triggerType == .platform)
            || (kind == .condition && element.conditionType == .platform)
    }

    private func typeName(_ element: AutomationElement) -> String {
        context.automationWords.platformName(kind: kind, key: element.typeKey)
            ?? strings.elements.typeName(kind: kind, type: element.typeKey)
    }

    private func unsupported(_ element: AutomationElement) -> String {
        switch kind {
        case .trigger: strings.editor.unsupportedTrigger(element.typeKey)
        case .condition: strings.editor.unsupportedCondition(element.typeKey)
        case .action, .unknown: strings.editor.unsupportedAction
        }
    }

    private func text(_ keyPath: WritableKeyPath<AutomationElement, String?>) -> Binding<String> {
        Binding(
            get: { element[keyPath: keyPath] ?? "" },
            set: { newValue in
                var changed = element
                changed[keyPath: keyPath] = newValue
                value = changed.value
            }
        )
    }

    private func flag(_ keyPath: WritableKeyPath<AutomationElement, Bool>) -> Binding<Bool> {
        Binding(
            get: { element[keyPath: keyPath] },
            set: { newValue in
                var changed = element
                changed[keyPath: keyPath] = newValue
                value = changed.value
            }
        )
    }

    @ViewBuilder
    private func rowOptions(_ element: AutomationElement) -> some View {
        HAInput(label: strings.editor.alias, text: text(\.alias), isDisabled: isReadOnly)
        if kind == .trigger, element.triggerType != .list {
            HAInput(label: strings.editor.triggerId, text: text(\.triggerId), keepsCase: true, isDisabled: isReadOnly)
        }
        if kind == .action {
            HASwitchField(
                label: strings.editor.continueOnError,
                helper: strings.editor.continueOnErrorDescription,
                isOn: flag(\.continuesOnError),
                isDisabled: isReadOnly
            )
        }
    }

    @ViewBuilder
    private func menu(_ element: AutomationElement) -> some View {
        if kind == .action {
            Button {
                Task { await run() }
            } label: {
                Label(strings.editor.runAction, systemSymbol: .play)
            }
        }
        if kind == .condition {
            Button {
                Task { await test() }
            } label: {
                Label(strings.editor.testCondition, systemSymbol: .checkmarkCircle)
            }
        }
        if element.hasForm || isPlatform(element) {
            Button {
                showsYAML.toggle()
            } label: {
                Label(showsYAML ? strings.editor.editUI : strings.editor.editYAML, systemSymbol: .listBullet)
            }
        }
        if !isReadOnly {
            Divider()
            Button {
                var changed = element
                changed.isEnabled.toggle()
                value = changed.value
            } label: {
                Label(
                    element.isEnabled ? strings.editor.disable : strings.editor.enable,
                    systemSymbol: element.isEnabled ? .stopCircle : .playCircle
                )
            }
            Button(role: .destructive) {
                // The inspector closes with its block; dismissing from there would leave the page.
                if onClose == nil {
                    if let column {
                        column.back()
                    } else {
                        dismiss()
                    }
                }
                onDelete()
            } label: {
                Label(strings.editor.delete, systemSymbol: .trash)
            }
        }
    }

    /// Runs the action once, as the frontend's "Run action" does: checked first, then performed.
    private func run() async {
        if case let .success(checked) = await host.automations(
            .validate(triggers: nil, conditions: nil, actions: [value])
        ), checked["actions"]?["valid"]?.boolValue == false {
            let reason = checked["actions"]?["error"]?.stringValue ?? ""
            outcome = Outcome(message: "\(strings.editor.invalidAction): \(reason)", isError: true)
            return
        }
        switch await host.automations(.runActions([value])) {
        case .success:
            outcome = Outcome(message: strings.editor.runActionSuccess, isError: false)
        case let .failure(failure):
            let message = [strings.editor.runActionError, failure.message].compactMap { $0 }.joined(separator: ": ")
            outcome = Outcome(message: message, isError: true)
        }
    }

    /// Asks the server whether the condition holds right now.
    private func test() async {
        switch await host.automations(.testCondition(condition: value, variables: nil)) {
        case let .success(answer):
            let passes = answer["result"]?.boolValue == true
            outcome = Outcome(
                message: passes ? strings.editor.conditionPasses : strings.editor.conditionFails,
                isError: !passes
            )
        case let .failure(failure):
            let message = [strings.editor.invalidCondition, failure.message].compactMap { $0 }.joined(separator: ": ")
            outcome = Outcome(message: message, isError: true)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAutomationElementEditor(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .trigger,
            value: .constant(["trigger": "state", "entity_id": ["person.bruno"], "to": "home", "for": "00:05:00"]),
            isReadOnly: false,
            onDelete: {}
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}

#Preview("Platform") {
    NavigationStack {
        DashboardAutomationElementEditor(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .trigger,
            value: .constant(["trigger": "state", "entity_id": ["person.bruno"], "to": "home", "for": "00:05:00"]),
            isReadOnly: false,
            onDelete: {}
        )
    }
    .environment(\.dashboardAutomationEditorStyle, .platform)
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
