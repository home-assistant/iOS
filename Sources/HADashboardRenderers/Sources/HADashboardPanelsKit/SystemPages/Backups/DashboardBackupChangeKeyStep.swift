/// The steps of replacing the encryption key (`dialog-change-backup-encryption-key`), or of
/// setting the first one, which has no key to save before (`dialog-set-backup-encryption-key`).
enum DashboardBackupChangeKeyStep: String, CaseIterable {
    /// Saving the key about to be replaced.
    case current
    /// The new key.
    case new
    case done
}
