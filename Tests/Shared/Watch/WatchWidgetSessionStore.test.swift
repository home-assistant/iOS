import Foundation
@testable import Shared
import Testing

struct WatchWidgetSessionStoreTests {
    private let keychain = InMemoryKeychainItems()
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
    private let serverId = "server-1"

    private var store: WatchWidgetSessionStore {
        WatchWidgetSessionStore(keychain: keychain.store, now: { now })
    }

    /// Has the app save a server, and puts what it wrote where the widget looks for it.
    private func signIn(access: String = "app", refresh: String = "refresh", expiresIn seconds: TimeInterval) throws {
        let appKeychain = FakeServerManagerKeychain()
        let servers = ServerManagerImpl(
            keychain: appKeychain,
            historicKeychain: FakeServerManagerKeychain(),
            mirrorStore: FakeServerManagerMirrorStore()
        )
        servers.add(identifier: .init(rawValue: serverId), serverInfo: with(.fake()) {
            $0.token = TokenInfo(
                accessToken: access,
                refreshToken: refresh,
                expiration: now.addingTimeInterval(seconds)
            )
        })
        let data = try #require(appKeychain.data[serverId])
        keychain.store.write(data, ServerKeychainRecord.service, serverId)
    }

    private func session() throws -> WatchWidgetSession {
        try #require(store.session(forServerId: serverId))
    }

    @Test func usesTheSessionOfTheApp() throws {
        try signIn(expiresIn: 600)
        let session = try session()
        #expect(session.refreshToken == "refresh")
        #expect(session.accessToken == "app")
        #expect(session.expiration == now.addingTimeInterval(600))
        #expect(store.session(forServerId: "other") == nil)
    }

    @Test func thereIsNoSessionWithoutARefreshToken() throws {
        try signIn(access: "", refresh: "", expiresIn: 600)
        #expect(store.session(forServerId: serverId) == nil)
    }

    @Test func thereIsNoSessionInAnUnreadableEntry() {
        keychain.store.write(Data("not json".utf8), ServerKeychainRecord.service, serverId)
        #expect(store.session(forServerId: serverId) == nil)
    }

    @Test func aTokenAboutToExpireIsNotUsed() throws {
        try signIn(expiresIn: 60)
        let session = try session()
        #expect(session.refreshToken == "refresh")
        #expect(session.accessToken == nil)
        #expect(session.expiration == nil)
    }

    @Test func aTokenAskedForIsUsedUntilTheAppHasANewerOne() throws {
        try signIn(expiresIn: 0)
        let entry = keychain.items[[ServerKeychainRecord.service, serverId]]
        let kept = try store.keep(accessToken: "widget", expiration: now.addingTimeInterval(1800), for: session())
        let next = try session()
        #expect(kept == next)
        #expect(next.accessToken == "widget")
        // The app's entry is the app's to write.
        #expect(keychain.items[[ServerKeychainRecord.service, serverId]] == entry)

        try signIn(expiresIn: 3600)
        let newer = try session()
        #expect(newer.accessToken == "app")
    }

    @Test func aTokenOfAnEarlierSessionIsNotUsed() throws {
        try signIn(expiresIn: 0)
        _ = try store.keep(accessToken: "widget", expiration: now.addingTimeInterval(1800), for: session())
        try signIn(refresh: "new-refresh", expiresIn: 0)
        let session = try session()
        #expect(session.refreshToken == "new-refresh")
        #expect(session.accessToken == nil)
    }

    @Test func theRefreshTokenIsNotCopied() throws {
        try signIn(refresh: "secret-refresh", expiresIn: 0)
        _ = try store.keep(accessToken: "widget", expiration: now.addingTimeInterval(1800), for: session())
        let data = try #require(keychain.items[[WatchWidgetSessionStore.accessTokenService, serverId]])
        let text = try #require(String(data: data, encoding: .utf8))
        #expect(!text.contains("secret-refresh"))
    }

    @Test func aRefusedTokenIsNotUsedAgain() throws {
        try signIn(expiresIn: 600)
        try store.reject(session())
        let refused = try session()
        #expect(refused.accessToken == nil)

        _ = store.keep(accessToken: "widget", expiration: now.addingTimeInterval(1800), for: refused)
        let renewed = try session()
        #expect(renewed.accessToken == "widget")

        // Refusing that one does not bring the first back.
        store.reject(renewed)
        let refusedAgain = try session()
        #expect(refusedAgain.accessToken == nil)
    }

    @Test func nothingIsKeptForASessionThatWasReplaced() throws {
        try signIn(expiresIn: 600)
        let earlier = try session()
        try signIn(refresh: "new-refresh", expiresIn: 600)
        let items = keychain.items

        store.reject(earlier)
        let kept = store.keep(accessToken: "widget", expiration: now.addingTimeInterval(1800), for: earlier)

        #expect(kept == nil)
        #expect(keychain.items == items)
    }

    @Test func refusingAnOlderTokenLaterDoesNotBringTheNewerOneBack() throws {
        try signIn(expiresIn: 600)
        let first = try session()
        let second = try #require(store.keep(
            accessToken: "widget",
            expiration: now.addingTimeInterval(1800),
            for: first
        ))
        store.reject(second)
        store.reject(first)
        let refused = try session()
        #expect(refused.accessToken == nil)
    }

    @Test func refusingASessionWithoutATokenChangesNothing() throws {
        try signIn(expiresIn: 0)
        let items = keychain.items
        try store.reject(session())
        #expect(keychain.items == items)
    }

    @Test func forgettingAServerLeavesTheAppsSession() throws {
        try signIn(expiresIn: 0)
        _ = try store.keep(accessToken: "widget", expiration: now.addingTimeInterval(1800), for: session())
        store.forget(serverId: serverId)
        let session = try session()
        #expect(session.refreshToken == "refresh")
        #expect(session.accessToken == nil)
    }
}
