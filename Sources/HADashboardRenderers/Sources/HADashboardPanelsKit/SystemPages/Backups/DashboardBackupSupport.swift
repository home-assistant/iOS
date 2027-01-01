import HADashboardUIKit
import SwiftUI

/// What the backups' pages all work out the same way: whether the server runs a Supervisor, what
/// a location is called, how a size is written.
@MainActor
enum DashboardBackupSupport {
    /// `computeBackupAgentName`: this system in the page's words, a network storage by its name,
    /// another by its integration's.
    static func name(
        of agentId: String,
        among agents: [BackupAgent],
        host: some DashboardSystemPagesHost,
        strings: SystemPagesBackupStrings
    ) -> String {
        BackupAgent.name(of: agentId, among: agents, integrationName: host.context.presenter.integrationName)
            ?? strings.thisSystem
    }

    /// The cloud account, which says whether backups can go there; `nil` when the server does not
    /// have the cloud integration or does not say.
    static func cloudStatus(_ host: some DashboardSystemPagesHost, components: Set<String>) async -> CloudStatus? {
        guard components.contains("cloud"),
              case let .success(value) = await host.systemPages(.networkCloudStatus) else {
            return nil
        }
        return CloudStatus(value: value)
    }

    /// `_availableAgents`: every location, the cloud only when signed in to it.
    static func availableAgents(_ agents: [BackupAgent], cloudStatus: CloudStatus?) -> [BackupAgent] {
        agents.filter { $0.id != BackupAgent.cloud || cloudStatus?.isLoggedIn == true }
    }

    /// What the frontend's `bytesToString` writes for nothing at all, in every language.
    static let zeroSize = "0 Bytes"

    /// A size as the frontend's `bytesToString` says it, in the system's own units and the
    /// user's language. Nothing is "0 Bytes" as the frontend writes it, not the "Zero kB" the
    /// system spells out.
    static func size(_ bytes: Double, locale: Locale) -> String {
        guard bytes > 0 else {
            return zeroSize
        }
        return Measurement(value: bytes, unit: UnitInformationStorage.bytes)
            .formatted(.byteCount(style: .file).locale(locale))
    }

    /// The icon of a location: a disk, a network storage, or its integration's.
    static func icon(of agentId: String) -> MaterialDesignIcons {
        BackupAgent.isLocal(agentId) ? .harddiskIcon : BackupAgent.isNetworkMount(agentId) ? .nasIcon : .cloudIcon
    }
}
