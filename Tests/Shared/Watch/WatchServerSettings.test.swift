import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

@Suite(.isolatedEnvironment)
struct WatchServerSettingsTests {
    init() throws {
        let database = try DatabaseQueue()
        try WatchServerSettingsTable().createIfNeeded(database: database)
        Current.database = { database }
    }

    @Test func everythingIsOnUntilItIsChanged() {
        let settings = WatchServerSettings(serverId: "home")
        #expect(settings.isShown)
        #expect(settings.showsHome)
        #expect(WatchServerSettings.all().isEmpty)
        #expect(WatchServerSettings.hiddenServerIds().isEmpty)
        #expect(WatchServerSettings.serverIdsWithoutHome().isEmpty)
    }

    @Test func aHiddenServerHasNoHomeEither() throws {
        try WatchServerSettings(serverId: "hidden", isShown: false).save()
        try WatchServerSettings(serverId: "plain", showsHome: false).save()
        #expect(WatchServerSettings.hiddenServerIds() == ["hidden"])
        #expect(WatchServerSettings.serverIdsWithoutHome() == ["hidden", "plain"])
    }

    @Test func savingAgainReplacesWhatThereWas() throws {
        try WatchServerSettings(serverId: "home", isShown: false).save()
        try WatchServerSettings(serverId: "home", showsHome: false).save()
        #expect(WatchServerSettings.all() == [WatchServerSettings(serverId: "home", showsHome: false)])
        WatchServerSettings.delete(serverId: "home")
        #expect(WatchServerSettings.all().isEmpty)
    }

    @Test func aServerIsShownWhenTheSettingsCanNotBeRead() throws {
        let empty = try DatabaseQueue()
        Current.database = { empty }
        #expect(WatchServerSettings.hiddenServerIds().isEmpty)
        WatchServerSettings.delete(serverId: "home")
    }

    @Test func theWatchUsesTheServersThatAreShown() throws {
        let servers = FakeServerManager(initial: 2)
        Current.servers = servers
        try WatchServerSettings(serverId: servers.all[0].identifier.rawValue, isShown: false).save()
        #expect(Current.servers.shownOnWatch == [servers.all[1]])
    }

    /// The table is there after an update, and a second launch leaves what is in it.
    @Test func theTableIsMadeOnce() throws {
        try WatchServerSettings(serverId: "home", isShown: false).save()
        try WatchServerSettingsTable().createIfNeeded(database: Current.database())
        #expect(WatchServerSettings.hiddenServerIds() == ["home"])
        let columns = try Current.database().read { db in
            try db.columns(in: GRDBDatabaseTable.watchServerSettings.rawValue).map(\.name)
        }
        #expect(Set(columns) == Set(DatabaseTables.WatchServerSettings.allCases.map(\.rawValue)))
    }
}
