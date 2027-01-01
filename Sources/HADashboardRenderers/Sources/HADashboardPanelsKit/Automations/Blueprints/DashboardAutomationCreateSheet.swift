import HADashboardUIKit
import SwiftUI

/// The sheet the automations' and scripts' plus opens (`ha-dialog-new-automation`): start from
/// scratch, or from one of the server's blueprints, with the way to more of them. More than five
/// blueprints come with a search.
struct DashboardAutomationCreateSheet<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let domain: AutomationsItemDomain
    /// Called with the blueprint chosen, or `nil` to start from scratch, as the sheet leaves.
    let onChoose: (Blueprint?) -> Void
    /// Those the server could read; `nil` while they are read.
    @State private var blueprints: [Blueprint]?
    /// The server's version, which says what documentation to open.
    @State private var version: String?
    @State private var query = ""

    private var words: AutomationsBlueprintStrings {
        strings.blueprints
    }

    var body: some View {
        NavigationStack {
            Group {
                if let blueprints, blueprints.count > 5 {
                    list.searchable(text: $query, prompt: words.search)
                } else {
                    list
                }
            }
            .navigationTitle(domain == .script ? words.createScript : words.createAutomation)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .task {
            await load()
        }
    }

    private var list: some View {
        HAInsetList {
            Section {
                row(
                    domain == .script ? words.createEmptyScript : words.createEmptyAutomation,
                    domain == .script ? words.createEmptyScriptDescription : words.createEmptyAutomationDescription,
                    icon: .pencilOutlineIcon
                ) {
                    choose(nil)
                }
            }
            Section {
                if let blueprints {
                    let shown = blueprints.filter { $0.matches(query) }
                    ForEach(shown) { blueprint in
                        row(blueprint.name, words.source(of: blueprint), icon: icon(blueprint)) {
                            choose(blueprint)
                        }
                    }
                    if blueprints.isEmpty {
                        row(
                            words.createFromBlueprint,
                            words.createFromBlueprintDescription,
                            icon: .webIcon,
                            trailing: .openInNewIcon,
                            action: discover
                        )
                    } else if shown.isEmpty {
                        Text(words.noMatchingBlueprints)
                            .haTextStyle(.secondary)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
            } header: {
                Text(words.title)
            } footer: {
                if blueprints?.isEmpty == false {
                    Button(words.discoverMore, action: discover)
                        .haFont(.footnote)
                }
            }
        }
    }

    private func row(
        _ title: String,
        _ subtitle: String,
        icon: MaterialDesignIcons,
        trailing: MaterialDesignIcons = .chevronRightIcon,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.two) {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(Color.haPrimary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(Color(uiColor: .label))
                    Text(subtitle)
                        .multilineTextAlignment(.leading)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
                Spacer(minLength: DesignSystem.Spaces.one)
                MaterialDesignIconsImage(icon: trailing, size: 20)
                    .foregroundStyle(Color(uiColor: .tertiaryLabel))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.haBorderless)
    }

    /// `SOURCE_TYPE_ICONS`.
    private func icon(_ blueprint: Blueprint) -> MaterialDesignIcons {
        switch blueprint.sourceType {
        case .local: .fileIcon
        case .community, .unknown: .accountIcon
        case .homeassistant: .homeAssistantIcon
        }
    }

    private func choose(_ blueprint: Blueprint?) {
        onChoose(blueprint)
        dismiss()
    }

    private func discover() {
        host.context.perform(.openURL(DocumentationAddress.url(version: version, path: "/get-blueprints")))
    }

    /// Without an answer there is nothing to choose from but an empty one, as in the frontend.
    private func load() async {
        var loaded: [Blueprint] = []
        if let host = host as? any DashboardAutomationsHost,
           case let .success(value) = await host.automations(.blueprints(domain: domain)) {
            loaded = Blueprint.list(from: value, domain: domain).filter { $0.error == nil }
        }
        blueprints = loaded
        if case let .success(configuration) = await host.system(.coreConfiguration) {
            version = configuration["version"]?.stringValue
        }
    }
}

#Preview {
    DashboardAutomationCreateSheet(
        host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
        domain: .automation
    ) { _ in }
        .environmentObject(DashboardConfigPreviewFixtures.context)
}
