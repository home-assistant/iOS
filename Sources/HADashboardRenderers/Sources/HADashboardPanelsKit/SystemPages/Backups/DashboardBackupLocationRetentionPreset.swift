import Foundation

/// How a location says how many backups it keeps (`RetentionPreset` of
/// `ha-backup-config-retention`, with a location's own first choice).
enum DashboardBackupLocationRetentionPreset: String, CaseIterable {
    /// As the settings say for every location.
    case global
    case forever
    case custom

    /// The preset a location's own retention is; `nil` when it has none.
    init(_ retention: BackupRetention?) {
        guard let retention else {
            self = .global
            return
        }
        self = retention.copies == nil && retention.days == nil ? .forever : .custom
    }

    /// The retention picking the preset sets; a custom one starts from three backups.
    func retention(from current: BackupRetention?) -> BackupRetention? {
        switch self {
        case .global: nil
        case .forever: BackupRetention()
        case .custom: Self(current) == .custom ? current : BackupRetention(copies: 3)
        }
    }
}
