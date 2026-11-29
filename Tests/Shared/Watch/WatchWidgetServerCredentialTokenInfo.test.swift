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
        appRefreshToken: String?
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
            appRefreshToken: appRefreshToken
        )
    }

    @Test func tokenTheWidgetRefreshedFromTheAppTokenIsReturned() throws {
        let server = Server.fake()
        let defaults = try defaults(holding: [
            credential(for: server, refreshToken: "WidgetRefresh", appRefreshToken: server.info.token.refreshToken),
        ])

        let token = try #require(WatchWidgetServerCredential.tokenRefreshedByWidget(for: server, in: defaults))

        #expect(token.accessToken == "WidgetAccess")
        #expect(token.refreshToken == "WidgetRefresh")
        #expect(token.expiration == expiration)
    }

    @Test func nothingIsReturnedWhileTheWidgetHoldsTheAppToken() throws {
        let server = Server.fake()
        let current = server.info.token.refreshToken
        let defaults = try defaults(holding: [
            credential(for: server, refreshToken: current, appRefreshToken: current),
        ])

        #expect(WatchWidgetServerCredential.tokenRefreshedByWidget(for: server, in: defaults) == nil)
    }

    @Test func nothingIsReturnedWhenTheWidgetTokenComesFromAnotherAppToken() throws {
        let server = Server.fake()
        let defaults = try defaults(holding: [
            credential(for: server, refreshToken: "WidgetRefresh", appRefreshToken: "PreviousSessionRefresh"),
            credential(for: server, refreshToken: "WidgetRefresh", appRefreshToken: nil),
            credential(for: .fake(), refreshToken: "WidgetRefresh", appRefreshToken: server.info.token.refreshToken),
        ])

        #expect(WatchWidgetServerCredential.tokenRefreshedByWidget(for: server, in: defaults) == nil)
    }

    @Test func credentialStoredBeforeTheAppTokenWasRecordedStillDecodes() throws {
        let server = Server.fake()
        let current = try credential(for: server, refreshToken: "WidgetRefresh", appRefreshToken: "AppRefresh")
        let stored = try #require(String(data: JSONEncoder().encode([current]), encoding: .utf8))
        let legacy = stored.replacingOccurrences(of: "appRefreshToken", with: "unknown")

        let decoded = try JSONDecoder().decode([WatchWidgetServerCredential].self, from: Data(legacy.utf8))

        #expect(decoded.first?.refreshToken == "WidgetRefresh")
        #expect(decoded.first?.appRefreshToken == nil)
    }
}
