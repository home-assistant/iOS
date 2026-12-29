import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

/// What the phone's mirror tells the watch to do with each server.
@Suite(.isolatedEnvironment)
struct WatchDatabaseMirrorServerSettingsTests {
    private static let digestKey = "serverSettings"
    private static let hidden = WatchServerSettings(serverId: "cabin", isShown: false)

    init() throws {
        let database = try DatabaseQueue()
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        Current.database = { database }
    }

    private func mirror(_ settings: [WatchServerSettings]?) -> WatchDatabaseMirror {
        WatchDatabaseMirror(entities: nil, areas: nil, pipelines: nil, serverSettings: settings)
    }

    @Test(arguments: [WatchDatabaseMirror.legacyVersion, WatchDatabaseMirror.fullReferenceVersion])
    func aSnapshotCarriesThem(version: Int) throws {
        try Self.hidden.save()
        let snapshot = try WatchDatabaseMirror.snapshot(version: version)
        #expect(snapshot.serverSettings == [Self.hidden])
        #expect(snapshot.carriedDigestKeys.contains(Self.digestKey))
    }

    @Test func applyingReplacesThemAndNotCarryingThemKeepsThem() throws {
        try WatchServerSettings(serverId: "old", isShown: false).save()
        try mirror([Self.hidden]).apply()
        #expect(WatchServerSettings.all() == [Self.hidden])
        try mirror(nil).apply()
        #expect(WatchServerSettings.all() == [Self.hidden])
        try mirror([]).apply()
        #expect(WatchServerSettings.all().isEmpty)
    }

    @Test func surviveTheTripToTheWatch() throws {
        let decoded = try WatchDatabaseMirror.decodeForWatchThrowing(mirror([Self.hidden]).encodeForWatch())
        #expect(decoded.serverSettings == [Self.hidden])
        // A phone that knows nothing of them.
        let without = try WatchDatabaseMirror.decodeForWatchThrowing(mirror(nil).encodeForWatch())
        #expect(without.serverSettings == nil)
    }

    @Test func areSentAgainOnlyWhenTheyChange() {
        let sent = mirror([Self.hidden])
        let digests = sent.tableDigests()
        #expect(sent.omittingTables(matching: digests, currentDigests: digests).serverSettings == nil)
        let other = mirror([])
        let changed = other.omittingTables(matching: digests, currentDigests: other.tableDigests())
        #expect(changed.serverSettings == [])
    }

    /// Switched off for the last server that has one, the watch's is taken away.
    @Test func aHomeThatIsSwitchedOffIsNotSent() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try WatchHomeDashboardStore.$directoryOverride.withValue(directory) {
            Current.isTestFlight = true
            for serverId in ["home", "cabin"] {
                try WatchHomeDashboardStore.save(Data(serverId.utf8), serverId: serverId)
            }
            func sent() throws -> Set<String>? {
                try WatchDatabaseMirror.snapshot(version: WatchDatabaseMirror.fullReferenceVersion)
                    .homeDashboards.map { Set($0.keys) }
            }
            let all = try sent()
            #expect(all == ["home", "cabin"])
            try Self.hidden.save()
            let shown = try sent()
            #expect(shown == ["home"])
            try WatchServerSettings(serverId: "home", showsHome: false).save()
            let none = try sent()
            #expect(none == [])
        }
    }
}
