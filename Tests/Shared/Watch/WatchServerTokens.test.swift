import Foundation
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct WatchServerTokensTests {
    private static let synced = TokenInfo(
        accessToken: "SyncedAccess",
        refreshToken: "SyncedRefresh",
        expiration: Date(timeIntervalSinceReferenceDate: 100)
    )

    private static let refreshedOnWatch = TokenInfo(
        accessToken: "WatchAccess",
        refreshToken: "WatchRefresh",
        expiration: Date(timeIntervalSinceReferenceDate: 200)
    )

    private let defaults: UserDefaults

    init() throws {
        let suiteName = "WatchServerTokensTests.\(UUID().uuidString)"
        self.defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func rememberSynced(_ tokens: [String: TokenInfo]) throws {
        let snapshot = tokens.mapValues { token in with(ServerInfo.fake()) { $0.token = token } }
        try WatchServerTokens.rememberSynced(JSONEncoder().encode(snapshot), in: defaults)
    }

    private func watchServer(_ identifier: Identifier<Server>, token: TokenInfo) -> Server {
        Server.fake(identifier: identifier, update: { $0.token = token })
    }

    private func phone(_ identifier: Identifier<Server>, token: TokenInfo) -> FakeServerManager {
        let servers = FakeServerManager()
        servers.add(identifier: identifier, serverInfo: with(.fake()) { $0.token = token })
        return servers
    }

    @Test func tokenRefreshedOnTheWatchReplacesTheOneItWasSyncedFrom() throws {
        try rememberSynced(["server": Self.synced])
        let watch = watchServer("server", token: Self.refreshedOnWatch)
        let phone = phone("server", token: Self.synced)

        try WatchServerTokens.adopt(#require(WatchServerTokens.encoded(for: [watch], in: defaults)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "WatchRefresh")
        #expect(phone.all[0].info.token.accessToken == "WatchAccess")
    }

    @Test func tokenIsIgnoredWhenThePhoneNoLongerHoldsTheOneItWasSyncedFrom() throws {
        try rememberSynced(["server": Self.synced])
        let watch = watchServer("server", token: Self.refreshedOnWatch)
        let phone = phone("server", token: .init(
            accessToken: "PhoneAccess",
            refreshToken: "PhoneRefresh",
            expiration: Date(timeIntervalSinceReferenceDate: 50)
        ))

        try WatchServerTokens.adopt(#require(WatchServerTokens.encoded(for: [watch], in: defaults)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "PhoneRefresh")
    }

    @Test func tokenForAnUnknownServerIsIgnored() throws {
        try rememberSynced(["other": Self.synced])
        let watch = watchServer("other", token: Self.refreshedOnWatch)
        let phone = phone("server", token: Self.synced)

        try WatchServerTokens.adopt(#require(WatchServerTokens.encoded(for: [watch], in: defaults)), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "SyncedRefresh")
    }

    @Test func nothingIsSentWhileTheWatchHoldsTheTokenItWasSynced() throws {
        try rememberSynced(["unchanged": Self.synced, "placeholder": Self.synced])
        let unchanged = watchServer("unchanged", token: Self.synced)
        let neverSynced = watchServer("neverSynced", token: Self.refreshedOnWatch)
        let placeholder = watchServer("placeholder", token: ServerInfo.mirrorPlaceholderToken)

        #expect(WatchServerTokens.encoded(for: [unchanged, neverSynced, placeholder], in: defaults) == nil)
    }

    @Test func undecodableSnapshotLeavesWhatWasRememberedInPlace() throws {
        try rememberSynced(["server": Self.synced])

        WatchServerTokens.rememberSynced(Data("not servers".utf8), in: defaults)

        let watch = watchServer("server", token: Self.refreshedOnWatch)
        #expect(WatchServerTokens.encoded(for: [watch], in: defaults) != nil)
    }

    @Test func undecodablePayloadIsIgnored() {
        let phone = phone("server", token: Self.synced)

        WatchServerTokens.adopt(Data("not tokens".utf8), in: phone)

        #expect(phone.all[0].info.token.refreshToken == "SyncedRefresh")
    }

    @Test func emptyTokenIsNeverAdopted() throws {
        let token = try JSONSerialization.jsonObject(with: JSONEncoder().encode(ServerInfo.mirrorPlaceholderToken))
        let payload = try JSONSerialization.data(withJSONObject: [
            "server": ["token": token, "replaces": Self.synced.refreshTokenDigest],
        ])
        let phone = phone("server", token: Self.synced)

        WatchServerTokens.adopt(payload, in: phone)

        #expect(phone.all[0].info.token.refreshToken == "SyncedRefresh")
    }
}
