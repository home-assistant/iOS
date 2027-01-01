import Foundation

/// A download that waits for the key its backup was encrypted with, at a location.
struct DashboardBackupKeyRequest: Identifiable {
    let agentId: String

    var id: String { agentId }
}
