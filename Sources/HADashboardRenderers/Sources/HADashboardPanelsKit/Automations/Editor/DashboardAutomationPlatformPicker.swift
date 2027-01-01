import HADashboardUIKit
import SwiftUI

/// The triggers or conditions the integrations offer, to pick one from (the "by type" list of
/// the frontend's `add-automation-element-dialog`), in a sheet: each by the name the server's
/// translations give it, searchable by name and key.
struct DashboardAutomationPlatformPicker<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let kind: AutomationElementKind
    /// Called with what the picked one starts as.
    let onPick: (HADashboardValue) -> Void
    @State private var descriptions: [AutomationPlatformDescription]?
    @State private var words: [String: String] = [:]
    @State private var search = ""

    private var category: FrontendTranslationCategory {
        kind == .condition ? .conditions : .triggers
    }

    private func name(_ description: AutomationPlatformDescription) -> String {
        words[description.translationKey(category: category, "name")] ?? description.key
    }

    var body: some View {
        NavigationStack {
            Group {
                if let descriptions {
                    let shown = descriptions.filter { description in
                        search.isEmpty || description.key.localizedCaseInsensitiveContains(search)
                            || name(description).localizedCaseInsensitiveContains(search)
                    }
                    List(shown, id: \.key) { description in
                        Button {
                            onPick(element(description))
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(name(description))
                                    .haTextStyle(.primary)
                                Text(description.key)
                                    .haFont(.footnote.monospaced())
                                    .haTextStyle(.secondary)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always))
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(kind == .condition ? strings.editor.addCondition : strings.editor.addTrigger)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
            .task {
                await load()
            }
        }
        .haSoftTopEdge()
    }

    /// What a new trigger or condition of an integration starts as: its name, and its options'
    /// defaults.
    private func element(_ description: AutomationPlatformDescription) -> HADashboardValue {
        var fields: [String: HADashboardValue] =
            [kind == .condition ? "condition" : "trigger": .string(description.key)]
        let defaults = description.defaults
        if !defaults.isEmpty {
            fields["options"] = .object(defaults)
        }
        return .object(fields)
    }

    private func load() async {
        let subscription: AutomationsServerSubscription = kind == .condition ? .conditionPlatforms : .triggerPlatforms
        var found: [String: AutomationPlatformDescription] = [:]
        for await message in host.automationsUpdates(subscription) {
            found = AutomationPlatformDescription.descriptions(in: message)
            break
        }
        let domains = Set(found.values.map(\.domain)).sorted()
        if !domains.isEmpty, case let .success(answer) = await host.dataEntryFlow(
            .translations(category: category, integrations: domains)
        ) {
            words = (answer["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        }
        descriptions = found.values.sorted { name($0).localizedStandardCompare(name($1)) == .orderedAscending }
    }
}

#Preview {
    DashboardAutomationPlatformPicker(
        host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
        kind: .trigger,
        onPick: { _ in }
    )
}
