import Foundation

/// The actions the integrations' panels perform themselves, each as `<domain>.<service>`: the
/// Zigbee panel writes a cluster's attribute, issues a cluster's command and removes a device; the
/// Matter panel reads and changes a lock's users and credentials.
///
/// These are the only actions ``IntegrationsAppIntent`` performs.
public enum IntegrationsService: String, CaseIterable, Sendable {
    case zhaWriteAttribute = "zha.set_zigbee_cluster_attribute"
    case zhaIssueCommand = "zha.issue_zigbee_cluster_command"
    case zhaRemoveDevice = "zha.remove"
    case matterLockInfo = "matter.get_lock_info"
    case matterLockUsers = "matter.get_lock_users"
    case matterSetLockUser = "matter.set_lock_user"
    case matterClearLockUser = "matter.clear_lock_user"
    case matterSetLockCredential = "matter.set_lock_credential"

    /// The action of a domain by its name, when the panels perform it.
    public init?(domain: String, service: String) {
        self.init(rawValue: "\(domain).\(service)")
    }

    /// Whether the action is performed on an entity it is given as its target: a lock's are, a
    /// Zigbee device is named in the action's own data.
    public var takesTarget: Bool {
        switch self {
        case .matterLockInfo, .matterLockUsers, .matterSetLockUser, .matterClearLockUser, .matterSetLockCredential:
            true
        case .zhaWriteAttribute, .zhaIssueCommand, .zhaRemoveDevice:
            false
        }
    }
}
