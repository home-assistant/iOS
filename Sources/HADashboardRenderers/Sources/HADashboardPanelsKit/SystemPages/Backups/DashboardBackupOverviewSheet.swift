import Foundation

/// The sheets the backups' overview opens.
enum DashboardBackupOverviewSheet: Identifiable, Hashable {
    /// The first setup; the card that opens it has said the welcome already.
    case setup(skipsWelcome: Bool)
    case manualBackup
    case upload
    case encryptionKey

    var id: Self {
        self
    }
}
