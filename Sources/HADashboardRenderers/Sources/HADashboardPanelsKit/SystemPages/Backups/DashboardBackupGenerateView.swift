import HADashboardUIKit
import SwiftUI

/// Choosing a manual backup (`dialog-generate-backup`), in a sheet's stack, in the frontend's two
/// steps: what it holds, then its name and where it is kept. `onCreate` is handed what
/// `backup/generate` is sent with, and the sheet closes.
struct DashboardBackupGenerateView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let agents: [BackupAgent]
    private let password: String?
    private let hasSupervisor: Bool
    private let onCreate: (BackupGenerateParameters) -> Void
    @State private var draft = BackupGenerateDraft()
    @State private var isChoosingLocations: Bool

    init(
        host: Host,
        agents: [BackupAgent],
        password: String?,
        hasSupervisor: Bool,
        startsOnLocations: Bool = false,
        onCreate: @escaping (BackupGenerateParameters) -> Void
    ) {
        self.host = host
        self.agents = agents
        self.password = password
        self.hasSupervisor = hasSupervisor
        self.onCreate = onCreate
        _isChoosingLocations = State(initialValue: startsOnLocations)
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var allAgentIds: [String] {
        agents.map(\.id)
    }

    var body: some View {
        HAInsetList {
            if isChoosingLocations {
                locations
            } else {
                DashboardBackupDataSection(
                    includeHomeAssistant: $draft.includeHomeAssistant,
                    includeDatabase: $draft.includeDatabase,
                    includeFolders: $draft.includeFolders,
                    includeAllAddons: $draft.includeAllAddons,
                    hasSupervisor: hasSupervisor
                )
            }
        }
        .navigationTitle(isChoosingLocations ? strings.synchronization : strings.backupData)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                if isChoosingLocations {
                    Button(strings.back, systemImage: "chevron.backward") {
                        isChoosingLocations = false
                    }
                } else {
                    CloseButton()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                if isChoosingLocations {
                    Button(strings.createBackup) {
                        onCreate(draft.parameters(
                            allAgentIds: allAgentIds,
                            password: password,
                            hasSupervisor: hasSupervisor
                        ))
                        dismiss()
                    }
                    .disabled(!draft.canCreate(allAgentIds: allAgentIds))
                } else {
                    Button(strings.next) {
                        showLocations()
                    }
                    .disabled(draft.hasNoData(hasSupervisor: hasSupervisor))
                }
            }
        }
    }

    @ViewBuilder
    private var locations: some View {
        let disabled = draft.disabledAgentIds(among: allAgentIds)
        Section {
            HAInput(label: strings.backupName, text: $draft.name, keepsCase: true)
                .listRowInsets(EdgeInsets())
        }
        Section {
            Picker(selection: $draft.usesAllAgents) {
                if disabled.isEmpty {
                    Text(strings.locationsAll(allAgentIds.count)).tag(true)
                }
                Text(strings.custom).tag(false)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(strings.locations)
                    Text(strings.locationsDescription)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            if !disabled.isEmpty {
                HAAlertView(title: strings.cloudAlertTitle, alertType: .info) {
                    Text(strings.cloudAlertDescription)
                }
                .listRowInsets(EdgeInsets())
            }
        }
        if !draft.usesAllAgents {
            Section(strings.locations) {
                ForEach(agents) { agent in
                    Toggle(isOn: Binding(get: { draft.agentIds.contains(agent.id) }, set: { isOn in
                        draft.agentIds.removeAll { $0 == agent.id }
                        if isOn {
                            draft.agentIds.append(agent.id)
                        }
                    })) {
                        Text(DashboardBackupSupport.name(of: agent.id, among: agents, host: host, strings: strings))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .disabled(disabled.contains(agent.id))
                }
            }
            .toggleStyle(.haSwitch)
        }
    }

    /// `willUpdate` on the second step: a location that cannot take the backup is dropped, which
    /// makes the choice a custom one.
    private func showLocations() {
        let disabled = draft.disabledAgentIds(among: allAgentIds)
        if !disabled.isEmpty {
            let chosen = draft.usesAllAgents ? allAgentIds : draft.agentIds
            draft.usesAllAgents = false
            draft.agentIds = chosen.filter { !disabled.contains($0) }
        }
        isChoosingLocations = true
    }
}

#Preview {
    NavigationStack {
        DashboardBackupGenerateView(
            host: DashboardSystemPagesPreviewHost(),
            agents: SystemPagesBackupFixtures.agentList,
            password: nil,
            hasSupervisor: true
        ) { _ in }
    }
}
