import HADashboardUIKit
import SwiftUI

/// The parameters of the action in the actions tool, folded: every one of them for the YAML mode,
/// with an example of a target and a way to start from the examples, and the ones without a
/// control for the UI mode.
struct DashboardActionParametersSection: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    let action: ServerAction
    /// What the integration calls and says of each field, in the user's language.
    let words: AutomationServerWords
    let isYAML: Bool
    /// The integration's page of the documentation.
    let documentation: URL?
    let onFillExamples: () -> Void
    @State private var isExpanded: Bool

    init(
        action: ServerAction,
        words: AutomationServerWords,
        isYAML: Bool,
        documentation: URL?,
        onFillExamples: @escaping () -> Void
    ) {
        self.action = action
        self.words = words
        self.isYAML = isYAML
        self.documentation = documentation
        self.onFillExamples = onFillExamples
        self._isExpanded = State(initialValue: isYAML)
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    private var fields: [ServerActionField] {
        isYAML ? action.fields : action.fields.filter { !$0.hasSelector }
    }

    var body: some View {
        if !fields.isEmpty {
            Section {
                DisclosureGroup(
                    isYAML ? strings.actionsAllParameters : strings.actionsYAMLParameters,
                    isExpanded: $isExpanded
                ) {
                    if isYAML, action.acceptsTarget {
                        Text(LocalizedStringKey(strings.actionsAcceptsTarget))
                            .haFont(.footnote)
                    }
                    ForEach(fields) { field in
                        row(field)
                    }
                    if isYAML {
                        Button(strings.actionsFillExamples, action: onFillExamples)
                    }
                }
            } footer: {
                if isYAML, let documentation {
                    Link(strings.actionsIntegrationDocumentation, destination: documentation)
                        .haFont(.footnote)
                }
            }
        }
    }

    private func row(_ field: ServerActionField) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(field.isRequired ? "\(field.key) *" : field.key)
                .haFont(.subheadline.monospaced())
            if let description = words.fieldDescription(action.id, field: field.key) ?? field.description {
                Text(description)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
            if let example = field.example {
                Text(example)
                    .haFont(.footnote.monospaced())
                    .haTextStyle(.tertiary)
            }
        }
    }
}

#Preview {
    HAInsetList {
        DashboardActionParametersSection(
            action: ServerAction(
                domain: "light",
                service: "turn_on",
                acceptsTarget: true,
                fields: [ServerActionField(key: "brightness_pct", description: "In percent.", example: "47")]
            ),
            words: AutomationServerWords(),
            isYAML: true,
            documentation: URL(string: "https://www.home-assistant.io/integrations/light"),
            onFillExamples: {}
        )
    }
}
