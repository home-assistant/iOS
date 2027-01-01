import HADashboardUIKit
import SwiftUI

/// The form of a trigger or condition an integration offers (`ha-automation-trigger-platform`,
/// `ha-automation-condition-platform`): the target it takes, and its options with the control
/// the server describes for each, called what the server's translations call them. One the
/// server does not describe is edited as YAML.
struct DashboardAutomationPlatformForm<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.haComponentStyle) private var style
    @ObservedObject var host: Host
    let kind: AutomationElementKind
    @Binding var value: HADashboardValue
    let isReadOnly: Bool
    @State private var description: AutomationPlatformDescription?
    @State private var words: [String: String] = [:]
    @State private var hasLoaded = false

    private var key: String {
        value[kind == .condition ? "condition" : "trigger"]?.stringValue ?? ""
    }

    private var category: FrontendTranslationCategory {
        kind == .condition ? .conditions : .triggers
    }

    var body: some View {
        if style == .platformRow {
            // On the fields together, each of their rows would load; this one is always there.
            HStack {
                Text(name ?? strings.elements.typeName(kind: kind, type: key))
                    .font(.headline)
                if !hasLoaded {
                    Spacer()
                    ProgressView()
                }
            }
            .task(id: key) {
                await load()
            }
            fields
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                fields
            }
            .task(id: key) {
                await load()
            }
        }
    }

    /// What the server's translations call it.
    private var name: String? {
        description.flatMap { words[$0.translationKey(category: category, "name")] }
    }

    @ViewBuilder
    private var fields: some View {
        if let description {
            if let name, style != .platformRow {
                HASectionTitle(name)
            }
            if let text = words[description.translationKey(category: category, "description")] {
                HAInputHelperText(text)
            }
            if description.target != nil || value["target"] != nil {
                DashboardSelectorView(
                    selector: HADashboardSelector(["target": description.target ?? .object([:])]) ?? .template,
                    value: DashboardAutomationBindings.field($value, "target"),
                    label: strings.elements.platformTarget,
                    isRequired: true,
                    isDisabled: isReadOnly
                )
            }
            if !description.fields.isEmpty {
                DashboardFormView(
                    fields: description.fields,
                    data: Binding(
                        get: { AutomationDuration.formData(value["options"]?.objectValue ?? [:]) },
                        set: { newValue in
                            let merged = AutomationDuration.merge(
                                newValue,
                                into: value["options"]?.objectValue ?? [:]
                            )
                            DashboardAutomationBindings.field($value, "options").wrappedValue = .object(merged)
                        }
                    ),
                    isDisabled: isReadOnly,
                    label: { field, _ in
                        words[description.translationKey(category: category, "fields.\(field.name).name")]
                            ?? field.name
                    },
                    helper: { field, _ in
                        words[description.translationKey(category: category, "fields.\(field.name).description")]
                    },
                    localize: { key in
                        strings.elements.optionLabels[key.replacingOccurrences(of: ".options.", with: ".")]
                    }
                )
            }
        } else if hasLoaded {
            HAAlertView(
                kind == .condition
                    ? strings.editor.unsupportedCondition(key)
                    : strings.editor.unsupportedTrigger(key),
                alertType: .info
            )
            DashboardAutomationYAMLField(label: key, value: $value, isDisabled: isReadOnly)
        } else if style != .platformRow {
            ProgressView()
                .frame(maxWidth: .infinity)
        }
    }

    /// The server's description of this trigger or condition, from the first message that has it,
    /// and the integration's words for it.
    private func load() async {
        let subscription: AutomationsServerSubscription = kind == .condition ? .conditionPlatforms : .triggerPlatforms
        var found: AutomationPlatformDescription?
        for await message in host.automationsUpdates(subscription) {
            if let described = AutomationPlatformDescription.descriptions(in: message)[key] {
                found = described
                break
            }
        }
        if let found, case let .success(answer) = await host.dataEntryFlow(
            .translations(category: category, integrations: [found.domain])
        ) {
            words = (answer["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        }
        description = found
        hasLoaded = true
    }
}

#Preview {
    ScrollView {
        DashboardAutomationPlatformForm(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .trigger,
            value: .constant([
                "trigger": "light.turned_on", "target": ["entity_id": "light.floor_lamp"],
                "options": ["behavior": "each"],
            ]),
            isReadOnly: false
        )
        .padding()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
