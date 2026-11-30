import Foundation
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct WatchServerTokensTests {
    private let defaults: UserDefaults

    init() throws {
        let suiteName = "WatchServerTokensTests.\(UUID().uuidString)"
        self.defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func token(_ name: String) -> TokenInfo {
        .init(
            accessToken: "\(name)Access",
            refreshToken: "\(name)Refresh",
            expiration: Date(timeIntervalSinceReferenceDate: 100)
        )
    }

    private func server(_ identifier: Identifier<Server> = "server", holding name: String) -> Server {
        Server.fake(identifier: identifier, update: { $0.token = token(name) })
    }

    private func rememberSynced(_ name: String, for servers: [Server]) throws {
        let snapshot = Dictionary(uniqueKeysWithValues: servers.map { server in
            (server.identifier.rawValue, with(ServerInfo.fake()) { $0.token = token(name) })
        })
        try WatchServerTokens.rememberSynced(JSONEncoder().encode(snapshot), for: servers, in: defaults)
    }

    private func phone(holding name: String) -> FakeServerManager {
        let servers = FakeServerManager()
        servers.add(identifier: "server", serverInfo: with(.fake()) { $0.token = token(name) })
        return servers
    }

    private func advertise(_ watch: Server) -> Data? {
        WatchServerTokens.encoded(for: [watch], in: defaults)
    }

    @Test func tokenRefreshedOnTheWatchReplacesTheOneItWasSyncedFrom() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }
        let phone = phone(holding: "Synced")

        try WatchServerTokens.adopt(#require(advertise(watch)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "WatchRefresh")
        #expect(phone.all[0].info.token.accessToken == "WatchAccess")
    }

    @Test func laterRefreshIsAdoptedByAPhoneThatTookAnEarlierOne() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("First") }
        let phone = phone(holding: "Synced")
        try WatchServerTokens.adopt(#require(advertise(watch)), in: phone)
        #expect(phone.all[0].info.token.refreshToken == "FirstRefresh")

        watch.update { $0.token = token("Second") }
        try WatchServerTokens.adopt(#require(advertise(watch)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "SecondRefresh")
    }

    @Test func tokenIsIgnoredWhenThePhoneHoldsOneTheWatchNeverHeld() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }
        let phone = phone(holding: "NewLogin")

        try WatchServerTokens.adopt(#require(advertise(watch)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "NewLoginRefresh")
    }

    @Test func snapshotTheWatchDidNotTakeDoesNotBecomeWhatItsTokenReplaces() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }
        try rememberSynced("NewLogin", for: [watch])
        let phone = phone(holding: "NewLogin")

        try WatchServerTokens.adopt(#require(advertise(watch)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "NewLoginRefresh")
    }

    @Test func snapshotTheWatchTookStartsOver() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }
        #expect(advertise(watch) != nil)

        try rememberSynced("Watch", for: [watch])

        #expect(advertise(watch) == nil)
    }

    @Test func nothingIsSentBeforeTheWatchRefreshes() throws {
        let synced = server("synced", holding: "Synced")
        try rememberSynced("Synced", for: [synced])
        let neverSynced = server("neverSynced", holding: "Watch")
        let placeholder = Server.fake(identifier: "placeholder", update: {
            $0.token = ServerInfo.mirrorPlaceholderToken
        })

        #expect(WatchServerTokens.encoded(for: [synced, neverSynced, placeholder], in: defaults) == nil)

        neverSynced.update { $0.token = token("Refreshed") }
        #expect(WatchServerTokens.encoded(for: [synced, neverSynced, placeholder], in: defaults) != nil)
    }

    @Test func serverMissingFromTheSnapshotIsForgotten() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }
        #expect(advertise(watch) != nil)

        try rememberSynced("Synced", for: [server("other", holding: "Synced")])

        #expect(advertise(watch) == nil)
    }

    @Test func undecodableSnapshotLeavesWhatWasRememberedInPlace() throws {
        let watch = server(holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }

        WatchServerTokens.rememberSynced(Data("not servers".utf8), for: [watch], in: defaults)

        #expect(advertise(watch) != nil)
    }

    @Test func payloadThatCannotBeUsedIsIgnored() throws {
        let phone = phone(holding: "Synced")
        let watch = server("unknown", holding: "Synced")
        try rememberSynced("Synced", for: [watch])
        watch.update { $0.token = token("Watch") }
        let placeholder = try JSONSerialization
            .jsonObject(with: JSONEncoder().encode(ServerInfo.mirrorPlaceholderToken))
        let empty = try JSONSerialization.data(withJSONObject: [
            "server": ["token": placeholder, "replaces": [token("Synced").refreshTokenDigest]],
        ])

        WatchServerTokens.adopt(Data("not tokens".utf8), in: phone)
        try WatchServerTokens.adopt(#require(advertise(watch)), in: phone)
        WatchServerTokens.adopt(empty, in: phone)

        #expect(phone.all[0].info.token.refreshToken == "SyncedRefresh")
    }
}
