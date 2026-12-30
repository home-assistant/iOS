import Foundation
@testable import Shared
import SharedTesting
import Testing

/// The screens ask for the archive of the logs this way, which builds it away from the main thread.
///
/// `.sharedState`: the archive is built on another queue, which reads the app's own environment.
@Suite(.sharedState)
struct XCGLoggerMakeArchiveTests {
    @Test func theArchiveIsBuiltWithoutHoldingTheCaller() async throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = false
        defer { Current.isCatalyst = previousCatalyst }
        try FileManager.default.createDirectory(at: AppConstants.LogsDirectory, withIntermediateDirectories: true)

        let built = await Current.Log.makeArchive()

        let url = try #require(built)
        defer { try? FileManager.default.removeItem(at: url) }
        #expect(url.lastPathComponent.hasSuffix(".logs.zip"))
        #expect(FileManager.default.fileExists(atPath: url.path))
    }
}
