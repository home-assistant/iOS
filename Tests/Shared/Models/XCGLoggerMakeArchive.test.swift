import Foundation
@testable import Shared
import SharedTesting
import Testing
import XCGLogger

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

    /// Building on the caller's thread would hold the main one for as long as it takes.
    @MainActor @Test func theArchiveIsNotBuiltOnTheCallersThread() async {
        let expected = URL(fileURLWithPath: "/tmp/built.logs.zip")
        var builtOnMainThread: Bool?

        let built = await XCGLogger.makeArchive {
            builtOnMainThread = Thread.isMainThread
            return expected
        }

        #expect(built == expected)
        #expect(builtOnMainThread == false)
    }

    @Test func twoArchivesBuiltOneAfterTheOtherAreTwoFiles() throws {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = false
        defer { Current.isCatalyst = previousCatalyst }
        try FileManager.default.createDirectory(at: AppConstants.LogsDirectory, withIntermediateDirectories: true)

        let first = try #require(Current.Log.archiveURL())
        defer { try? FileManager.default.removeItem(at: first) }
        let second = try #require(Current.Log.archiveURL())
        defer { try? FileManager.default.removeItem(at: second) }

        #expect(first != second)
    }
}
