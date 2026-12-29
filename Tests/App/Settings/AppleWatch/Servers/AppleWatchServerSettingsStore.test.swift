import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
@MainActor
struct AppleWatchServerSettingsStoreTests {
    private final class Pushes: @unchecked Sendable {
        var reasons: [WatchMirrorPushCoordinator.Reason] = []
    }

    private let server = Server.fake(identifier: "home")

    init() throws {
        let database = try DatabaseQueue()
        try WatchServerSettingsTable().createIfNeeded(database: database)
        Current.database = { database }
    }

    @Test func aChangeIsKeptAndSentToTheWatch() {
        let pushes = Pushes()
        WatchMirrorPushCoordinator.$scheduleOverride.withValue({ pushes.reasons.append($0) }) {
            let store = AppleWatchServerSettingsStore()
            #expect(store.settings(for: server).isShown)
            store.setShowsHome(false, for: server)
            store.setShown(false, for: server)
            #expect(store.hiddenServerIds == ["home"])
        }
        #expect(pushes.reasons == [.serversChanged, .serversChanged])
        let expected = WatchServerSettings(serverId: "home", isShown: false, showsHome: false)
        #expect(WatchServerSettings.all() == [expected])
        #expect(AppleWatchServerSettingsStore().settings(for: server) == expected)
    }

    @Test func aChangeThatCanNotBeKeptIsNotShown() throws {
        let empty = try DatabaseQueue()
        Current.database = { empty }
        let pushes = Pushes()
        WatchMirrorPushCoordinator.$scheduleOverride.withValue({ pushes.reasons.append($0) }) {
            let store = AppleWatchServerSettingsStore()
            store.setShown(false, for: server)
            #expect(store.settings(for: server).isShown)
        }
        #expect(pushes.reasons.isEmpty)
    }
}
