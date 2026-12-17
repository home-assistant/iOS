import HAKit
import SwiftUI

/// A script's details: whether it is running, and the buttons that cancel it and run it. The
/// app's side of the frontend's `more-info-script`.
///
/// A script can ask for values before it runs. The frontend has a form for them; here they are
/// listed, and running such a script says that filling them in has no native version yet.
struct DashboardMoreInfoScriptView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The script as it was written, for what it is for and what it asks for before it runs.
    @State private var configuration: HADashboardValue?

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
        let hasFields = !fields.isEmpty
        Group {
            if hasFields {
                script(rules, state: state, hasFields: true) { fieldList }
            } else {
                script(rules, state: state, hasFields: false) { EmptyView() }
            }
        }
        .task(id: entity.entityId) {
            configuration = await context.loadScriptConfiguration(entity.entityId)
        }
    }

    /// What the script asks for before it runs, by field.
    private var fields: [String: HADashboardValue] {
        configuration?["fields"]?.objectValue ?? [:]
    }

    private func script(
        _ rules: ScriptRules,
        state: String,
        hasFields: Bool,
        @ViewBuilder fields: () -> some View
    ) -> some View {
        HAMoreInfoScript(
            state: state,
            lastTriggered: rules.lastTriggered,
            now: now,
            description: configuration?["description"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 },
            queueText: rules.queued.map(context.strings.scriptRunningQueued),
            fieldsTitle: context.strings.scriptRunScript,
            cancelTitle: rules.cancelsAll ? context.strings.scriptCancelAll : context.strings.scriptCancel,
            runTitle: context.strings.scriptRun,
            canCancel: rules.canCancel,
            canRun: EntityActivityState(rawValue: entity.state) != .unavailable,
            onCancel: { context.callService(domain: .script, service: .turnOff, entityId: entity.entityId) },
            onRun: {
                if hasFields {
                    // The values it asks for cannot be given here yet.
                    context.perform(.unavailable(.scriptFields))
                } else {
                    context.callService(domain: .script, service: .turnOn, entityId: entity.entityId)
                }
            },
            fields: fields
        )
    }

    /// What the script asks for, by name, with what each is for.
    private var fieldList: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            ForEach(fields.keys.sorted(), id: \.self) { key in
                HAListItemText(
                    headline: fields[key]?["name"]?.stringValue ?? key,
                    supportingText: fields[key]?["description"]?.stringValue,
                    wrapsSupportingText: true
                )
            }
            Text(context.strings.scriptFieldsUnavailable)
                .font(.system(size: 12))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("script.goodnight", "off", ["friendly_name": "Goodnight"]) {
        DashboardMoreInfoScriptView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
