import HADashboardUIKit
import SwiftUI

/// The entities the voice assistants are given (`ha-config-voice-assistants-expose`): searchable,
/// each with the assistants it is exposed to and its aliases, narrowed to the assistants the
/// address names (`?assistants=`). A row opens the entity's voice settings; rows can be removed one
/// by one or selected to expose or stop exposing several at once, after the frontend's question;
/// "Expose entities" adds more.
public struct DashboardVoiceExposePage<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject private var host: Host
    @State private var exposure: VoiceExposure?
    @State private var entries: [String: VoiceEntityEntry] = [:]
    @State private var failure: String??
    @State private var search = ""
    @State private var isSelecting = false
    @State private var selected: Set<String> = []
    @State private var isAdding = false
    /// What the selection is asked to be done with: `true` to expose, `false` to stop exposing.
    @State private var confirming: Bool?
    /// What the server said of the last change it refused.
    @State private var refusal: String?
    private let assistants: [String]

    /// - Parameter assistants: the assistants the address asks for, as it writes them; empty for all.
    public init(host: Host, assistants: [String] = []) {
        self.host = host
        self.assistants = assistants
    }

    public var body: some View {
        Group {
            if let exposure {
                list(exposure)
            } else {
                DashboardSystemLoadingView(failure: failure)
            }
        }
        .systemPagesFailureAlert($refusal)
        .navigationTitle(strings.expose)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
        .sheet(isPresented: $isAdding) {
            if let exposure {
                NavigationStack {
                    DashboardVoiceExposeEntitiesPage(host: host, exposure: exposure) { entityIds in
                        Task { await expose(entityIds, true) }
                    }
                }
                .modifier(host.surroundings())
            }
        }
    }

    private func list(_ exposure: VoiceExposure) -> some View {
        let shown = rows(exposure)
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if shown.isEmpty {
                    HAEmptyStateView(icon: .devicesIcon, description: strings.noExposedEntities)
                } else {
                    HAGroupedList {
                        ForEach(shown) { row in
                            DashboardVoiceExposeRow(
                                host: host,
                                row: row,
                                aliases: entries[row.entityId]?.writtenAliases ?? [],
                                isSelected: isSelecting ? selected.contains(row.entityId) : nil,
                                onSelect: { toggle(row.entityId) },
                                onRemove: { Task { await expose([row.entityId], false) } }
                            )
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .searchable(text: $search, prompt: Text(strings.searchEntities(shown.count)))
        .refreshable {
            await load()
        }
        .dashboardBottomButtons {
            if isSelecting, !selected.isEmpty {
                HStack(spacing: DesignSystem.Spaces.two) {
                    exposeButton(true, exposure)
                    exposeButton(false, exposure)
                }
            }
        }
        .toolbar {
            if isSelecting {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(strings.done) {
                        isSelecting = false
                        selected = []
                    }
                }
            } else {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(strings.select, systemSymbol: .checkmarkCircle) {
                        isSelecting = true
                    }
                    .disabled(shown.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(strings.exposeEntities, systemSymbol: .plus) {
                        isAdding = true
                    }
                }
            }
        }
    }

    /// Exposes what is selected, or stops exposing it, after asking.
    private func exposeButton(_ shouldExpose: Bool, _ exposure: VoiceExposure) -> some View {
        let names = exposure.actionAssistants.map(strings.assistantName).joined(separator: ", ")
        return Button(shouldExpose ? strings.expose : strings.unexpose) {
            confirming = shouldExpose
        }
        .buttonStyle(.secondaryButton)
        .confirmationDialog(
            shouldExpose ? strings.exposeConfirmTitle : strings.unexposeConfirmTitle,
            isPresented: Binding(get: { confirming == shouldExpose }, set: { isAsking in
                if !isAsking, confirming == shouldExpose {
                    confirming = nil
                }
            }),
            titleVisibility: .visible
        ) {
            Button(shouldExpose ? strings.expose : strings.unexpose) {
                let entityIds = Array(selected)
                selected = []
                isSelecting = false
                Task { await expose(entityIds, shouldExpose) }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: {
            Text(
                shouldExpose
                    ? strings.exposeConfirmText(selected.count, names)
                    : strings.unexposeConfirmText(selected.count, names)
            )
        }
    }

    /// The rows by name, the ones the search finds by name, id or alias.
    private func rows(_ exposure: VoiceExposure) -> [VoiceExposureRow] {
        let context = host.context
        let entityIds = context.states.all.map(\.entityId)
        return exposure.rows(entityIds: entityIds)
            .map { (row: $0, name: context.entityName($0.entityId)) }
            .filter { item in
                search.isEmpty || item.name.localizedCaseInsensitiveContains(search)
                    || item.row.entityId.localizedCaseInsensitiveContains(search)
                    || (entries[item.row.entityId]?.writtenAliases ?? [])
                    .contains { $0.localizedCaseInsensitiveContains(search) }
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map(\.row)
    }

    private func toggle(_ entityId: String) {
        if selected.contains(entityId) {
            selected.remove(entityId)
        } else {
            selected.insert(entityId)
        }
    }

    private func expose(_ entityIds: [String], _ shouldExpose: Bool) async {
        guard let exposure, !entityIds.isEmpty else {
            return
        }
        let result = await host.voice(.exposeEntities(
            assistants: exposure.actionAssistants.map(\.rawValue),
            entityIds: entityIds,
            shouldExpose: shouldExpose
        ))
        if case let .failure(error) = result {
            refusal = error.message ?? strings.unknownError
        }
        await load()
    }

    private func load() async {
        // A server without Cloud answers nothing about it: nobody is signed in then.
        let cloud = await host.voice(.cloudStatus, CloudStatus.init(value:)) ?? CloudStatus()
        switch await host.voice(.exposedEntities) {
        case let .success(value):
            exposure = VoiceExposure(
                exposed: ExposedEntities(value: value),
                cloud: cloud,
                available: cloud.availableAssistants(components: host.context.hass.components),
                filter: VoiceExposure.assistants(assistants)
            )
        case let .failure(error):
            if exposure == nil {
                failure = .some(error.message)
            }
            return
        }
        let entityIds = host.context.hass.entities.keys.sorted()
        entries = await host.voice(.entityEntries(entityIds: entityIds), VoiceEntityEntry.entries(from:)) ?? entries
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceExposePage(host: DashboardVoicePreviewHost(), assistants: ["conversation"])
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
