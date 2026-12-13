import Foundation
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct WatchWidgetServerCredentialTokenInfoTests {
    private let expiration = Date(timeIntervalSinceReferenceDate: 100)

    private func defaults(holding credentials: [WatchWidgetServerCredential]) throws -> UserDefaults {
        let suiteName = "WatchWidgetServerCredentialTokenInfoTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        WatchWidgetServerCredential.write(credentials, to: defaults)
        return defaults
    }

    private func credential(
        for server: Server,
        refreshToken: String,
        superseding superseded: [String]? = nil
    ) throws -> WatchWidgetServerCredential {
        let baseURL = try #require(URL(string: "http://homeassistant.local:8123"))
        return WatchWidgetServerCredential(
            serverId: server.identifier.rawValue,
            baseURL: baseURL,
            token: "WidgetAccess",
            expiration: expiration,
            refreshToken: refreshToken,
            clientID: WatchWidgetServerCredential.clientID(isDebug: false),
            clientCertLabel: nil,
            trustExceptions: [],
            supersededRefreshTokens: superseded
        )
    }

    @Test func tokenTheWidgetRefreshedFromTheAppTokenIsReturned() throws {
        let server = Server.fake()
        let current = server.info.token.refreshToken
        let defaults = try defaults(holding: [
            credential(for: server, refreshToken: "WidgetRefresh", superseding: ["Earlier", current, "Later"]),
        ])

        let token = try #require(WatchWidgetServerCredential.tokenRefreshedByWidget(for: server, in: defaults))

        #expect(token.accessToken == "WidgetAccess")
        #expect(token.refreshToken == "WidgetRefresh")
        #expect(token.expiration == expiration)
    }

    @Test func nothingIsReturnedUnlessTheWidgetTokenReplacedTheAppToken() throws {
        let server = Server.fake()
        let current = server.info.token.refreshToken
        let defaults = try defaults(holding: [
            credential(for: server, refreshToken: current),
            credential(for: server, refreshToken: "WidgetRefresh", superseding: ["PreviousSessionRefresh"]),
            credential(for: .fake(), refreshToken: "WidgetRefresh", superseding: [current]),
        ])

        #expect(WatchWidgetServerCredential.tokenRefreshedByWidget(for: server, in: defaults) == nil)
    }

    @Test func credentialsAboutToBeWrittenKeepATokenTheWidgetRefreshedMeanwhile() throws {
        let refreshed = Server.fake()
        let untouched = Server.fake()
        let fromApp = try [
            credential(for: refreshed, refreshToken: "AppRefresh"),
            credential(for: untouched, refreshToken: "AppRefresh"),
        ]
        let defaults = try defaults(holding: [
            credential(for: refreshed, refreshToken: "WidgetRefresh", superseding: ["AppRefresh"]),
            credential(for: untouched, refreshToken: "OlderRefresh"),
        ])

        let written = WatchWidgetServerCredential.keepingTokensRefreshedByWidget(fromApp, in: defaults)

        #expect(written.map(\.refreshToken) == ["WidgetRefresh", "AppRefresh"])
    }

    @Test func refreshTokensAreRecordedAsSupersededOnlyWhenTheyChange() throws {
        let server = Server.fake()
        let fresh = try credential(for: server, refreshToken: "First")
        let refreshed = try credential(for: server, refreshToken: "Second", superseding: ["First"])

        #expect(fresh.refreshTokensSuperseded(by: "First") == nil)
        #expect(fresh.refreshTokensSuperseded(by: "Second") == ["First"])
        #expect(refreshed.refreshTokensSuperseded(by: "Second") == ["First"])
        #expect(refreshed.refreshTokensSuperseded(by: "Third") == ["First", "Second"])
        #expect(refreshed.supersedes(refreshToken: "First"))
        #expect(!refreshed.supersedes(refreshToken: "Second"))
        #expect(!fresh.supersedes(refreshToken: "First"))
    }

    @Test func supersededRefreshTokensAreCapped() throws {
        let many = (0 ..< 40).map { "Token\($0)" }
        let credential = try credential(for: .fake(), refreshToken: "Current", superseding: many)

        let superseded = try #require(credential.refreshTokensSuperseded(by: "Next"))

        #expect(superseded.count == 16)
        #expect(superseded.last == "Current")
    }

    @Test func credentialStoredBeforeSupersededTokensWereRecordedStillDecodes() throws {
        let current = try credential(for: .fake(), refreshToken: "WidgetRefresh", superseding: ["AppRefresh"])
        let stored = try #require(String(data: JSONEncoder().encode([current]), encoding: .utf8))
        let legacy = stored.replacingOccurrences(of: "supersededRefreshTokens", with: "unknown")

        let decoded = try JSONDecoder().decode([WatchWidgetServerCredential].self, from: Data(legacy.utf8))

        #expect(decoded.first?.refreshToken == "WidgetRefresh")
        #expect(decoded.first?.supersededRefreshTokens == nil)
    }
}
