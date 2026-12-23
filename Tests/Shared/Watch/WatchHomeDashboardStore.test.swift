import Foundation
@testable import Shared
import SharedTesting
import Testing

/// The files each server's home dashboard is kept in, on the phone and on the watch. Every test has a
/// folder of its own.
@Suite(.isolatedEnvironment)
struct WatchHomeDashboardStoreTests {
    private func withDirectory(_ body: () throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try WatchHomeDashboardStore.$directoryOverride.withValue(directory, operation: body)
    }

    @Test func hasNothingBeforeAnythingIsSaved() throws {
        try withDirectory {
            #expect(WatchHomeDashboardStore.serverIds.isEmpty)
            #expect(WatchHomeDashboardStore.loadAll().isEmpty)
            #expect(WatchHomeDashboardStore.load(serverId: "s1") == nil)
        }
    }

    @Test func savingTellsWhetherAnythingChanged() throws {
        try withDirectory {
            let first = try WatchHomeDashboardStore.save(Data("a".utf8), serverId: "s1")
            let same = try WatchHomeDashboardStore.save(Data("a".utf8), serverId: "s1")
            let other = try WatchHomeDashboardStore.save(Data("b".utf8), serverId: "s1")

            #expect(first)
            #expect(!same)
            #expect(other)
            #expect(WatchHomeDashboardStore.load(serverId: "s1") == Data("b".utf8))
        }
    }

    /// An identifier that would otherwise be a path of its own comes back as it was.
    @Test func keepsAnyServerIdentifier() throws {
        try withDirectory {
            let serverId = "../a server/1.json"
            try WatchHomeDashboardStore.save(Data("a".utf8), serverId: serverId)

            #expect(WatchHomeDashboardStore.serverIds == [serverId])
            #expect(WatchHomeDashboardStore.loadAll() == [serverId: Data("a".utf8)])
        }
    }

    @Test func removesTheServersThatAreGone() throws {
        try withDirectory {
            try WatchHomeDashboardStore.save(Data("a".utf8), serverId: "s1")
            try WatchHomeDashboardStore.save(Data("b".utf8), serverId: "s2")

            WatchHomeDashboardStore.removeAll(except: ["s2", "s3"])

            #expect(WatchHomeDashboardStore.serverIds == ["s2"])
        }
    }

    @Test func replacingLeavesOnlyTheNewContents() throws {
        try withDirectory {
            try WatchHomeDashboardStore.save(Data("a".utf8), serverId: "s1")
            try WatchHomeDashboardStore.save(Data("b".utf8), serverId: "s2")

            let contents = ["s2": Data("c".utf8), "s3": Data("d".utf8)]
            try WatchHomeDashboardStore.replaceAll(with: contents)

            #expect(WatchHomeDashboardStore.loadAll() == contents)
        }
    }

    @Test func replacingWithTheSameContentsChangesNothing() throws {
        try withDirectory {
            let contents = ["s1": Data("a".utf8)]
            let first = try WatchHomeDashboardStore.replaceAll(with: contents)
            let again = try WatchHomeDashboardStore.replaceAll(with: contents)
            #expect(first)
            #expect(!again)
        }
    }
}
