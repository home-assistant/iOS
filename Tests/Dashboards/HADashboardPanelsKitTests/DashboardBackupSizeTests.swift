import Foundation
@testable import HADashboardPanelsKit
import Testing

/// A backup's size, and the total of several, as the backups pages write it.
@MainActor
struct DashboardBackupSizeTests {
    private let english = Locale(identifier: "en_US")

    /// The frontend's `bytesToString` writes nothing at all as "0 Bytes"; the system's formatter
    /// would spell it out ("Zero kB").
    @Test func nothingIsWrittenAsTheFrontendWritesIt() {
        #expect(DashboardBackupSupport.size(0, locale: english) == "0 Bytes")
        #expect(
            SystemPagesBackupStrings().totalSize(DashboardBackupSupport.size(0, locale: english))
                == "0 Bytes in total"
        )
        #expect(DashboardBackupSupport.size(-1, locale: english) == "0 Bytes")
    }

    @Test func aSizeIsWrittenInTheSystemsUnits() {
        #expect(DashboardBackupSupport.size(1_500_000, locale: english) == "1.5 MB")
        #expect(!DashboardBackupSupport.size(1, locale: english).lowercased().contains("zero"))
    }
}
