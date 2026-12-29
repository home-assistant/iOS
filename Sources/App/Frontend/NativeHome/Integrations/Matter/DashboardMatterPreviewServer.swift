import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Matter panel with: a small network, a node's diagnostics
/// with three fabrics, a ping, and a commissioning window. A fabric that is removed stays
/// removed; nothing is sent anywhere.
@MainActor
final class DashboardMatterPreviewServer {
    private(set) var diagnostics = DashboardMatterPreviewFixtures.diagnostics
    /// What a ping answers; an empty object draws "no address found".
    var ping = DashboardMatterPreviewFixtures.ping
    /// What a lock says of itself (the action `matter.get_lock_info`).
    var lockInfo = DashboardMatterPreviewFixtures.lockInfo
    /// A lock's users, kept as the pages change them.
    private(set) var lockUsers = DashboardMatterPreviewFixtures.lockUsers
    /// What the requests that do something say went wrong; `nil` for a server that does them.
    var failure: DashboardPanelError?

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: MatterServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .networkTopology:
            return .success(DashboardMatterPreviewFixtures.topology)
        case .nodeDiagnostics:
            return .success(diagnostics)
        case let .lockInfo(entityId):
            return .success(["response": .object([entityId: lockInfo])])
        case let .lockUsers(entityId):
            return .success(["response": .object([entityId: ["max_users": 10, "users": .array(lockUsers)]])])
        default:
            break
        }
        if let failure {
            return .failure(failure)
        }
        switch request {
        case .pingNode:
            return .success(ping)
        case .openCommissioningWindow:
            return .success(DashboardMatterPreviewFixtures.commissioning)
        case let .removeFabric(_, fabricIndex):
            let fabrics = (diagnostics["active_fabrics"]?.arrayValue ?? [])
                .filter { $0["fabric_index"]?.intValue != fabricIndex }
            diagnostics = diagnostics.merging(["active_fabrics": .array(fabrics)])
            return .success(.null)
        case let .setLockCredential(entityId, parameters):
            // The lock gives the credential a user of its own, in the first slot after the last.
            let index = (lockUsers.compactMap { $0["user_index"]?.intValue }.max() ?? 0) + 1
            lockUsers.append([
                "user_index": .number(Double(index)), "user_name": .null, "user_unique_id": .number(Double(index)),
                "user_status": "occupied_enabled",
                "user_type": .string((parameters.userType ?? .unrestrictedUser).rawValue), "credential_rule": "single",
                "credentials": [["type": .string(parameters.credentialType.rawValue), "index": .number(Double(index))]],
                "next_user_index": .null,
            ])
            let result: HADashboardValue = [
                "credential_index": .number(Double(index)), "user_index": .number(Double(index)),
                "next_credential_index": .number(Double(index + 1)),
            ]
            return .success(["response": .object([entityId: result])])
        case let .setLockUser(_, parameters):
            lockUsers = lockUsers.map { user in
                guard user["user_index"]?.intValue == parameters.userIndex else {
                    return user
                }
                var changes: [String: HADashboardValue] = [:]
                changes["user_name"] = parameters.userName.map(HADashboardValue.string)
                changes["user_type"] = parameters.userType.map { .string($0.rawValue) }
                return user.merging(changes)
            }
            return .success(.null)
        case let .clearLockUser(_, userIndex):
            lockUsers.removeAll { $0["user_index"]?.intValue == userIndex }
            return .success(.null)
        default:
            return .success(.null)
        }
    }

    /// What the server sends to a subscription.
    func events(_ subscription: MatterServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            continuation.yield(DashboardMatterPreviewFixtures.topology)
        }
    }
}
