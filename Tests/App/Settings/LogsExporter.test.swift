import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Handing the logs over: an archive for the share sheet, the logs' folder in Finder on the Mac.
///
/// `.sharedState`: the archive is built on another queue, which reads the app's own environment.
@Suite(.sharedState)
@MainActor
struct LogsExporterTests {
    @Test func anArchiveIsOfferedToTheShareSheet() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = false
        defer { Current.isCatalyst = previousCatalyst }

        let share = await LogsExporter.export()

        let url = try #require(share?.items.first as? URL)
        defer { try? FileManager.default.removeItem(at: url) }
        #expect(url.lastPathComponent.hasSuffix(".logs.zip"))
        #expect(FileManager.default.fileExists(atPath: url.path))
    }

    @Test func onTheMacTheLogsFolderIsOpenedInstead() async {
        let previousCatalyst = Current.isCatalyst
        let previousOpener = URLOpener.shared
        let opener = MockURLOpener()
        Current.isCatalyst = true
        URLOpener.shared = opener
        defer {
            Current.isCatalyst = previousCatalyst
            URLOpener.shared = previousOpener
        }

        let share = await LogsExporter.export()

        #expect(share == nil)
        #expect(opener.openedURLs.map(\.url) == [AppConstants.LogsDirectory])
    }
}
