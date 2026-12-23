import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

/// The home dashboards the phone's mirror carries to the watch, which keeps them as files.
@Suite(.isolatedEnvironment)
struct WatchDatabaseMirrorHomeDashboardsTests {
    private static let digestKey = "homeDashboards"

    private func withStore(_ body: () throws -> Void) throws {
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }

        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try WatchHomeDashboardStore.$directoryOverride.withValue(directory, operation: body)
    }

    private func mirror(_ homeDashboards: [String: Data]?) -> WatchDatabaseMirror {
        WatchDatabaseMirror(entities: nil, areas: nil, pipelines: nil, homeDashboards: homeDashboards)
    }

    @Test func onlyAFullReferenceSnapshotCarriesThem() throws {
        try withStore {
            try WatchHomeDashboardStore.save(Data("a".utf8), serverId: "s1")

            let legacy = try WatchDatabaseMirror.snapshot(version: WatchDatabaseMirror.legacyVersion)
            let full = try WatchDatabaseMirror.snapshot(version: WatchDatabaseMirror.fullReferenceVersion)

            #expect(legacy.homeDashboards == nil)
            #expect(full.homeDashboards == ["s1": Data("a".utf8)])
            #expect(full.carriedDigestKeys.contains(Self.digestKey))
        }
    }

    /// A phone that hasn't read any yet must not wipe what the watch has.
    @Test func aSnapshotWithoutAnyDoesNotCarryThem() throws {
        try withStore {
            let snapshot = try WatchDatabaseMirror.snapshot(version: WatchDatabaseMirror.fullReferenceVersion)
            #expect(snapshot.homeDashboards == nil)
            #expect(!snapshot.carriedDigestKeys.contains(Self.digestKey))
        }
    }

    @Test func survivesTheTripToTheWatch() throws {
        let contents = ["s1": Data("a".utf8), "s2": Data("b".utf8)]
        let decoded = try WatchDatabaseMirror.decodeForWatchThrowing(mirror(contents).encodeForWatch())
        #expect(decoded.homeDashboards == contents)

        let without = try WatchDatabaseMirror.decodeForWatchThrowing(mirror(nil).encodeForWatch())
        #expect(without.homeDashboards == nil)
    }

    @Test func applyingReplacesTheFilesAndNotCarryingThemKeepsThem() throws {
        try withStore {
            try WatchHomeDashboardStore.save(Data("old".utf8), serverId: "gone")

            let kept = try mirror(["s1": Data("a".utf8)]).apply()
            #expect(kept == [Self.digestKey])
            #expect(WatchHomeDashboardStore.loadAll() == ["s1": Data("a".utf8)])

            try mirror(nil).apply()
            #expect(WatchHomeDashboardStore.loadAll() == ["s1": Data("a".utf8)])
        }
    }

    @Test func areSentAgainOnlyWhenTheyChange() throws {
        let sent = mirror(["s1": Data("a".utf8), "s2": Data("b".utf8)])
        let digests = sent.tableDigests()
        #expect(digests[Self.digestKey] != nil)

        let same = mirror(["s2": Data("b".utf8), "s1": Data("a".utf8)])
        let unchanged = same.omittingTables(matching: digests, currentDigests: same.tableDigests())
        #expect(unchanged.homeDashboards == nil)

        let other = mirror(["s1": Data("b".utf8), "s2": Data("a".utf8)])
        let changed = other.omittingTables(matching: digests, currentDigests: other.tableDigests())
        #expect(changed.homeDashboards == other.homeDashboards)
    }

    /// A watch that lost its files asks for them, whatever it last received.
    @Test func aWatchWithoutFilesAsksForThem() throws {
        try withStore {
            #expect(WatchDatabaseMirror.digestKeysForEmptyLocalTables().contains(Self.digestKey))
            try WatchHomeDashboardStore.save(Data("a".utf8), serverId: "s1")
            #expect(!WatchDatabaseMirror.digestKeysForEmptyLocalTables().contains(Self.digestKey))
        }
    }

    /// Failing to keep them, here because a file is where their folder goes, costs them alone.
    @Test func applyingGoesOnWhenTheyCanNotBeKept() throws {
        try withStore {
            let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try Data().write(to: file)
            defer { try? FileManager.default.removeItem(at: file) }

            try WatchHomeDashboardStore.$directoryOverride.withValue(file) {
                let mirror = WatchDatabaseMirror(
                    entities: nil,
                    areas: nil,
                    pipelines: nil,
                    registry: [.init(serverId: "s1", entityId: "light.a", hidden: true)],
                    homeDashboards: ["s1": Data("a".utf8)]
                )
                let kept = try mirror.apply()

                // Not acknowledged, so that they are sent again.
                #expect(kept == ["registry"])
                #expect(WatchHomeDashboardStore.loadAll().isEmpty)
            }
            let entityIds = try Current.database().read { db in
                try EntityRegistryListForDisplay.Entity.fetchAll(db).map(\.entityId)
            }
            #expect(entityIds == ["light.a"])
        }
    }
}
