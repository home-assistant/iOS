import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
@MainActor
struct AppleWatchSignInStoreTests {
    private let defaults: UserDefaults
    private let servers = ["home", "beach"].map { Server.fake(identifier: .init(rawValue: $0)) }

    init() throws {
        self.defaults = try #require(UserDefaults(suiteName: "AppleWatchSignInStoreTests-\(UUID().uuidString)"))
    }

    private func store(isWatchAppInstalled: Bool = true) -> AppleWatchSignInStore {
        AppleWatchSignInStore(defaults: defaults, isWatchAppInstalled: { isWatchAppInstalled })
    }

    private func context(_ states: [String: String]) -> [String: Any] {
        [WatchContext.signIn.rawValue: states]
    }

    @Test func remembersWhatTheWatchSaid() {
        store().update(from: context(["home": "own", "beach": "iphone"]))
        let store = store()
        #expect(store.states == ["home": .own, "beach": .iPhone])
        #expect(store.pending(among: servers).map(\.identifier.rawValue) == ["beach"])
    }

    /// Nobody is reminded of a server they took off the watch.
    @Test func aHiddenServerIsNotPending() throws {
        let database = try DatabaseQueue()
        try WatchServerSettingsTable().createIfNeeded(database: database)
        Current.database = { database }
        let store = store()
        store.update(from: context(["home": "iphone", "beach": "ended"]))
        #expect(store.pending(among: servers).count == 2)
        try WatchServerSettings(serverId: "home", isShown: false).save()
        #expect(store.pending(among: servers).map(\.identifier.rawValue) == ["beach"])
    }

    /// Nothing was asked of someone whose watch app does not know of this yet, or is gone.
    @Test func asksNothingWithoutAWatchThatCanDoIt() {
        let old = store()
        old.update(from: ["watchModel": "Watch"])
        #expect(!old.isAnnouncementDue(servers: servers))
        let gone = store(isWatchAppInstalled: false)
        gone.update(from: context(["home": "iphone"]))
        #expect(!gone.isAnnouncementDue(servers: servers))
        #expect(gone.pending(among: servers).isEmpty)
    }

    /// A new watch, and one signed out of a server, are up to the person.
    @Test func onlyAWatchWithThePhonesSessionIsAnnounced() {
        let store = store()
        store.update(from: context(["home": "own", "beach": "signed_out"]))
        #expect(!store.isAnnouncementDue(servers: servers))
        #expect(store.pending(among: servers).isEmpty)
        store.update(from: context(["home": "ended"]))
        #expect(!store.isAnnouncementDue(servers: servers))
        #expect(store.pending(among: servers).count == 1)
        store.update(from: context(["home": "iphone"]))
        #expect(store.isAnnouncementDue(servers: servers))
        store.markSignedIn(to: servers[0])
        #expect(!store.isAnnouncementDue(servers: servers))
    }

    /// The watch may name a server the phone has removed since.
    @Test func aServerThatIsGoneCountsForNothing() {
        let store = store()
        store.update(from: context(["gone": "iphone"]))
        #expect(!store.isAnnouncementDue(servers: servers))
    }
}
