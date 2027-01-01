@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The choices of how many backups a location keeps, and what each one sends.
struct BackupLocationRetentionPresetTests {
    @Test
    func aRetentionIsOneOfTheChoices() {
        #expect(DashboardBackupLocationRetentionPreset(nil) == .global)
        #expect(DashboardBackupLocationRetentionPreset(BackupRetention()) == .forever)
        #expect(DashboardBackupLocationRetentionPreset(BackupRetention(copies: 5)) == .custom)
        #expect(DashboardBackupLocationRetentionPreset(BackupRetention(days: 7)) == .custom)
    }

    @Test
    func aChoiceSetsItsRetention() {
        let seven = BackupRetention(days: 7)
        #expect(DashboardBackupLocationRetentionPreset.global.retention(from: seven) == nil)
        #expect(DashboardBackupLocationRetentionPreset.forever.retention(from: seven) == BackupRetention())
        #expect(DashboardBackupLocationRetentionPreset.custom.retention(from: nil) == BackupRetention(copies: 3))
        #expect(DashboardBackupLocationRetentionPreset.custom.retention(from: seven) == seven)
    }
}
