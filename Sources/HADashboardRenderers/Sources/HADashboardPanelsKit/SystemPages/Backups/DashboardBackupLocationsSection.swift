import HADashboardUIKit
import SwiftUI

/// The locations the automatic backups are kept in (`ha-backup-config-agents`), each with its
/// switch and, in the settings, the way to its own page. Under them, in the settings, the chosen
/// locations the server no longer has, which can only be removed.
struct DashboardBackupLocationsSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @Binding private var draft: BackupSettings
    private let agents: [BackupAgent]
    private let cloudStatus: CloudStatus?
    private let onOpenSettings: ((String) -> Void)?

    /// - Parameter onOpenSettings: Opens a location's page; `nil` in the first setup, which has
    ///   no way there.
    init(
        host: Host,
        draft: Binding<BackupSettings>,
        agents: [BackupAgent],
        cloudStatus: CloudStatus?,
        onOpenSettings: ((String) -> Void)? = nil
    ) {
        self.host = host
        _draft = draft
        self.agents = agents
        self.cloudStatus = cloudStatus
        self.onOpenSettings = onOpenSettings
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    private var available: [BackupAgent] {
        DashboardBackupSupport.availableAgents(agents, cloudStatus: cloudStatus)
    }

    private var unavailableIds: [String] {
        draft.agentIds.filter { id in !available.contains { $0.id == id } }
    }

    var body: some View {
        Section {
            ForEach(available) { agent in
                row(agent.id)
            }
            if available.isEmpty, unavailableIds.isEmpty {
                Text(strings.locationsNone)
                    .haTextStyle(.secondary)
            } else if draft.agentIds.isEmpty {
                HAAlertView(title: strings.noLocation, alertType: .warning) {
                    Text(strings.noLocationDescription)
                }
                .listRowInsets(EdgeInsets())
            }
        } header: {
            Text(strings.locations)
        } footer: {
            if onOpenSettings != nil {
                Text(strings.settingsLocationsDescription)
            }
        }
        .toggleStyle(.haSwitch)
        if onOpenSettings != nil, !unavailableIds.isEmpty {
            Section(strings.locationsUnavailable) {
                ForEach(unavailableIds, id: \.self) { id in
                    HStack {
                        DashboardBackupLocationIcon(agentId: id)
                        Text(name(of: id))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Button {
                            draft.agentIds.removeAll { $0 == id }
                        } label: {
                            MaterialDesignIconsImage(icon: .closeIcon, size: 24)
                        }
                        .buttonStyle(.haBorderless)
                        .accessibilityLabel("\(strings.delete), \(name(of: id))")
                    }
                }
            }
        }
    }

    private func name(of id: String) -> String {
        DashboardBackupSupport.name(of: id, among: agents, host: host, strings: strings)
    }

    private func row(_ id: String) -> some View {
        let isOn = draft.agentIds.contains(id)
        return HStack(spacing: DesignSystem.Spaces.one) {
            DashboardBackupLocationIcon(agentId: id)
            VStack(alignment: .leading, spacing: 2) {
                Text(name(of: id))
                if let description = description(of: id) {
                    Text(description)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let onOpenSettings {
                Button {
                    onOpenSettings(id)
                } label: {
                    MaterialDesignIconsImage(icon: .cogOutlineIcon, size: 24)
                        .haTextStyle(.secondary)
                }
                .buttonStyle(.haBorderless)
                .accessibilityLabel("\(strings.locationSettings), \(name(of: id))")
            }
            // `haSwitch` draws its label whatever `labelsHidden` says, so the name is only spoken.
            Toggle(isOn: Binding(get: { isOn }, set: { choose(id, $0) })) {}
                .accessibilityLabel(name(of: id))
                // Without a subscription the cloud can be turned off, not on.
                .disabled(isCloudWithoutSubscription(id) && !isOn)
        }
    }

    private func choose(_ id: String, _ isOn: Bool) {
        draft.agentIds.removeAll { $0 == id }
        if isOn {
            draft.agentIds.append(id)
        }
    }

    private func isCloudWithoutSubscription(_ id: String) -> Bool {
        id == BackupAgent.cloud && cloudStatus?.isLoggedIn == true && cloudStatus?.hasActiveSubscription == false
    }

    /// `_description`: what the cloud keeps, or what a location is, whether it is encrypted and
    /// how many backups it keeps when it has settings of its own.
    private func description(of id: String) -> AttributedString? {
        if id == BackupAgent.cloud {
            return AttributedString(
                isCloudWithoutSubscription(id) ? strings.cloudNoSubscription : strings.cloudNote
            )
        }
        var parts: [AttributedString] = []
        if BackupAgent.isNetworkMount(id) {
            parts.append(AttributedString(strings.networkStorage))
        }
        if draft.unprotectedAgentIds.contains(id) {
            var warning = AttributedString(strings.encryptionTurnedOff)
            warning.foregroundColor = Color.haWarningColor
            parts.append(warning)
        }
        if let retention = draft.agentRetention[id] {
            parts.append(AttributedString(keeps(retention, isChosen: draft.agentIds.contains(id))))
        }
        guard var text = parts.first else {
            return nil
        }
        for part in parts.dropFirst() {
            text += AttributedString(" · ") + part
        }
        return text
    }

    private func keeps(_ retention: BackupRetention, isChosen: Bool) -> String {
        if !isChosen {
            strings.locationRetentionPaused
        } else if let copies = retention.copies {
            strings.locationKeepsBackups(copies)
        } else if let days = retention.days {
            strings.locationKeepsDays(days)
        } else {
            strings.locationKeepsAll
        }
    }
}

#Preview {
    List {
        DashboardBackupLocationsSection(
            host: DashboardSystemPagesPreviewHost(),
            draft: .constant(BackupSettings(
                agentIds: ["backup.local", "hassio.gone"],
                unprotectedAgentIds: ["backup.local"],
                agentRetention: ["backup.local": BackupRetention(copies: 5)]
            )),
            agents: SystemPagesBackupFixtures.agentList,
            cloudStatus: nil
        ) { _ in }
    }
}
