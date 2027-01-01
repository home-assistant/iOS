import HADashboardUIKit
import HAKit
import SwiftUI

/// A read-only page about an automation, a scene or a script, where its row on its page leads:
/// what it is called and what its description says, whether it is on, when it last ran, its mode,
/// area, category and labels, a scene's entities, and running it. Its editor and its traces are
/// pages of their own, which its last rows lead to by their address.
public struct DashboardAutomationDetailPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    /// The entity as it is now: its switch and when it last ran follow its state.
    @ObservedObject private var observed: DashboardEntityObservable
    private let entityId: String
    @State private var configuration: HADashboardValue?
    @State private var registries: ConfigRegistries?
    @State private var labels: [ConfigLabel] = []
    @State private var categories: [ConfigCategory] = []

    public init(host: Host, entityId: String) {
        self.host = host
        self.entityId = entityId
        self.observed = host.context.states.observable(for: entityId)
    }

    private var kind: ConfigAutomationKind? {
        ConfigAutomationKind(entityId: entityId)
    }

    public var body: some View {
        let entity = observed.entity
        let entry = registries?.entities.first { $0.entityId == entityId }
        HAInsetList {
            Section {
                DashboardConfigRow(title: context.entityName(entityId)) {
                    DashboardConfigIcon(icon: context.presenter.icon(entityId: entityId, entity: entity))
                }
                if let description = configuration?["description"]?.stringValue, !description.isEmpty {
                    Text(description)
                        .haTextStyle(.secondary)
                }
            }
            if let entity {
                Section {
                    if kind == .automation {
                        if entity.state == "unavailable" {
                            Text(strings.config.automationUnavailable)
                                .haTextStyle(.secondary)
                        } else {
                            Toggle(strings.config.automationEnabled, isOn: Binding(
                                get: { entity.state == "on" },
                                set: { context.setPower($0, entityId: entityId) }
                            ))
                        }
                    }
                    LabeledContent(
                        kind == .scene ? strings.config.lastActivated : strings.config.lastTriggered,
                        value: lastRun(entity)
                    )
                    if let mode = entity.attributes["mode"] as? String {
                        LabeledContent(strings.config.automationMode, value: mode.capitalized)
                    }
                    if let area = context.hass.area(entry.flatMap { registries?.areaId(of: $0) }) {
                        LabeledContent(strings.config.columnArea, value: area.name)
                    }
                    if let scope = kind?.categoryScope,
                       let categoryId = entry?.categories[scope.rawValue],
                       let category = categories.first(where: { $0.categoryId == categoryId }) {
                        LabeledContent(strings.config.category, value: category.name)
                    }
                    let entityLabels = labels.filter { entry?.labels.contains($0.labelId) == true }
                    if !entityLabels.isEmpty {
                        LabeledContent(
                            strings.config.labelsTitle,
                            value: entityLabels.map(\.name).joined(separator: ", ")
                        )
                    }
                }
                if kind == .scene, let members = entity.attributes["entity_id"] as? [String], !members.isEmpty {
                    Section(strings.config.sceneEntities) {
                        ForEach(members, id: \.self) { member in
                            DashboardEntityStateRow(entityId: member)
                        }
                    }
                }
                Section {
                    Button(action: run) {
                        Text(runTitle)
                    }
                    .disabled(entity.state == "unavailable")
                }
                DashboardAutomationEditorLinks(host: host, entity: entity)
            }
        }
        .navigationTitle(context.entityName(entityId))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            await load()
        }
    }

    private var runTitle: String {
        switch kind {
        case .scene: strings.config.activateScene
        case .script: strings.config.runScript
        default: strings.config.runActions
        }
    }

    private func run() {
        switch kind {
        case .automation:
            context.callService(domain: .automation, service: .trigger, entityId: entityId)
        case .scene:
            context.callService(domain: .scene, service: .turnOn, entityId: entityId)
        case .script:
            context.callService(domain: .script, service: .turnOn, entityId: entityId)
        case nil:
            break
        }
    }

    private func lastRun(_ entity: HAEntity) -> String {
        AutomationsLastRun.text(
            kind.flatMap { AutomationsLiveState(entity: entity).lastRun(of: $0) },
            presenter: context.presenter,
            never: strings.config.never
        )
    }

    private func load() async {
        switch kind {
        case .automation:
            configuration = await host.config(.automationConfiguration(entityId: entityId)) { $0["config"] }
                ?? configuration
        case .script:
            configuration = await host.config(.scriptConfiguration(entityId: entityId)) { $0["config"] }
                ?? configuration
        case .scene, nil:
            break
        }
        registries = await ConfigRegistries.load(from: host) ?? registries
        labels = await host.config(.labels, ConfigLabel.list(from:)) ?? labels
        if let scope = kind?.categoryScope {
            categories = await host.config(.categories(scope: scope), ConfigCategory.list(from:)) ?? categories
        }
    }
}

#Preview {
    NavigationStack {
        DashboardAutomationDetailPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            entityId: "automation.morning_lights"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
