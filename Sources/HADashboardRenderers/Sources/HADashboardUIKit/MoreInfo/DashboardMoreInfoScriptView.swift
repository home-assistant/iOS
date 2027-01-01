import HAKit
import SwiftUI

/// A script's details: whether it is running, and the buttons that cancel it and run it. The
/// app's side of the frontend's `more-info-script`.
///
/// A script can ask for values before it runs: they are a form, as the frontend's
/// `ha-service-control` draws them, and the script runs with what is filled in once every required
/// one is.
struct DashboardMoreInfoScriptView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The script as it was written, for what it is for and what it asks for before it runs.
    @State private var configuration: HADashboardValue?
    /// What is filled in for the script's fields.
    @State private var data: [String: HADashboardValue] = [:]

    let entity: HAEntity
    let now: Date

    var body: some View {
        let rules = ScriptRules(attributes: entity.attributes.dictionary)
        let strings = context.strings
        let state: String = switch rules.activity {
        case .idle: strings.scriptIdle
        case .running: strings.scriptRunningSingle
        case let .runningParallel(count): strings.scriptRunningParallel(count)
        }
        let fields = Self.formFields(configuration)
        Group {
            if fields.isEmpty {
                script(rules, state: state, fields: []) { EmptyView() }
            } else {
                script(rules, state: state, fields: fields) {
                    DashboardFormView(
                        fields: fields,
                        data: $data,
                        label: { field, _ in Self.fieldText(configuration, field.name, "name") ?? field.name },
                        helper: { field, _ in Self.fieldText(configuration, field.name, "description") }
                    )
                }
            }
        }
        .task(id: entity.entityId) {
            configuration = await context.loadScriptConfiguration(entity.entityId)
            data = HADashboardFormField.initialData(for: Self.formFields(configuration))
        }
    }

    /// What the script asks for before it runs, as a form's fields: each by its key, with its
    /// selector (a text one when it names none), whether it is required and what it starts with.
    /// Sorted by key, the order a field mapping keeps being lost on its way here.
    static func formFields(_ configuration: HADashboardValue?) -> [HADashboardFormField] {
        let fields = configuration?["fields"]?.objectValue ?? [:]
        return fields.keys.sorted().map { key in
            let field = fields[key] ?? [:]
            let selector = field["selector"].flatMap(HADashboardSelector.init) ?? .text(HADashboardTextSelector())
            return HADashboardFormField(
                name: key,
                kind: .selector(selector),
                isRequired: field["required"]?.boolValue ?? false,
                defaultValue: field["default"],
                raw: field
            )
        }
    }

    private static func fieldText(_ configuration: HADashboardValue?, _ key: String, _ text: String) -> String? {
        configuration?["fields"]?[key]?[text]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    private func script(
        _ rules: ScriptRules,
        state: String,
        fields formFields: [HADashboardFormField],
        @ViewBuilder fields: () -> some View
    ) -> some View {
        let isFilledIn = HADashboardFormField.missingRequired(formFields, in: data).isEmpty
        return HAMoreInfoScript(
            state: state,
            lastTriggered: rules.lastTriggered,
            now: now,
            description: configuration?["description"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 },
            queueText: rules.queued.map(context.strings.scriptRunningQueued),
            fieldsTitle: context.strings.scriptRunScript,
            cancelTitle: rules.cancelsAll ? context.strings.scriptCancelAll : context.strings.scriptCancel,
            runTitle: context.strings.scriptRun,
            canCancel: rules.canCancel,
            // A script that restarts always runs: it only cancels the run going on.
            canRun: EntityActivityState(rawValue: entity.state) != .unavailable
                && (isFilledIn || rules.mode == "restart"),
            onCancel: { context.callService(domain: .script, service: .turnOff, entityId: entity.entityId) },
            onRun: {
                if formFields.isEmpty {
                    context.callService(domain: .script, service: .turnOn, entityId: entity.entityId)
                } else {
                    // As the frontend runs a script with fields: as the action it is, with the values.
                    context.perform(.performAction(HADashboardServiceCall(
                        domain: Domain.script.rawValue,
                        service: String(entity.entityId.drop { $0 != "." }.dropFirst()),
                        data: .object(data)
                    )))
                }
            },
            fields: fields
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("script.goodnight", "off", ["friendly_name": "Goodnight"]) {
        DashboardMoreInfoScriptView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
