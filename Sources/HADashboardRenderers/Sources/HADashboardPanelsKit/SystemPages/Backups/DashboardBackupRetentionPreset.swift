import Foundation

/// The retention the settings offer in one tap (`RetentionPreset` of `ha-backup-config-retention`).
enum DashboardBackupRetentionPreset: String, CaseIterable {
    case threeCopies = "copies_3"
    case forever
    case custom

    /// The preset a retention is.
    init(_ retention: BackupRetention) {
        if retention.copies == 3, retention.days == nil {
            self = .threeCopies
        } else if retention.copies == nil, retention.days == nil {
            self = .forever
        } else {
            self = .custom
        }
    }

    /// The retention picking the preset sets; a custom one starts from what was there, or from
    /// three backups.
    func retention(from current: BackupRetention) -> BackupRetention {
        switch self {
        case .threeCopies: BackupRetention(copies: 3)
        case .forever: BackupRetention()
        case .custom: current.copies == nil && current.days == nil ? BackupRetention(copies: 3) : current
        }
    }
}
