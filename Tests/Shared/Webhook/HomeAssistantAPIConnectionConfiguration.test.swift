import Foundation
import HAKit
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// The configuration `HomeAssistantAPI` hands HAKit: how it picks the URL to connect to and how it
/// fetches the token the websocket authenticates with.
@Suite(.sharedState)
struct HomeAssistantAPIConnectionConfigurationTests {
    private final class Events: @unchecked Sendable {
        private let lock = NSLock()
        private var values: [ClientEvent] = []

        func add(_ event: ClientEvent) {
            lock.lock()
            values.append(event)
            lock.unlock()
        }

        var all: [ClientEvent] {
            lock.lock()
            defer { lock.unlock() }
            return values
        }
    }

    @Test func withoutAURLThereIsNothingToConnectTo() {
        let events = Events()
        Current.clientEventStore = MockClientEventStore(onAddEvent: events.add)
        let server = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
        }
        let api = HomeAssistantAPI(server: server)

        #expect(api.connection.configuration.connectionInfo() == nil)
        #expect(events.all.map(\.type) == [.networkRequest])
    }

    @Test func anHTTPSURLConnectsWithTheServersUserAgent() throws {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "https://configuration.example.com:8123"), for: .external)
            info.connection.clientCertificate = ClientCertificate(
                keychainIdentifier: "com.ha-ios.mtls.identity.configuration-test",
                displayName: "Missing"
            )
        }
        let api = HomeAssistantAPI(server: server)

        let info = try #require(api.connection.configuration.connectionInfo())

        #expect(info.url == URL(string: "https://configuration.example.com:8123"))
        #expect(info.userAgent == HomeAssistantAPI.userAgent)
    }

    @Test func aURLWithoutAHostCannotBeConnectedTo() {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "file:///tmp/home-assistant"), for: .external)
        }
        let api = HomeAssistantAPI(server: server)

        #expect(api.connection.configuration.connectionInfo() == nil)
    }

    @Test func aPlainHTTPURLConnectsWithoutAClientCertificate() throws {
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "http://configuration.example.com:8123"), for: .external)
        }
        let api = HomeAssistantAPI(server: server)

        let info = try #require(api.connection.configuration.connectionInfo())
        #expect(info.url == URL(string: "http://configuration.example.com:8123"))
    }

    @Test func aValidTokenIsHandedToTheWebsocket() async throws {
        let api = HomeAssistantAPI(server: .fake())

        let result: Swift.Result<String, Error> = await withCheckedContinuation { continuation in
            api.connection.configuration.fetchAuthToken { continuation.resume(returning: $0) }
        }

        try #expect(result.get() == "FakeAccessToken")
    }

    @Test func aTokenThatCannotBeRefreshedFailsTheFetch() async throws {
        let host = "token-refresh.example.com"
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "http://\(host):8123"), for: .external)
            info.token.expiration = Date(timeIntervalSince1970: 0)
        }
        let descriptor = stub(condition: isHost(host) && isPath("/auth/token")) { _ in
            HTTPStubsResponse(
                jsonObject: ["error": "invalid_grant"],
                statusCode: 400,
                headers: ["Content-Type": "application/json"]
            )
        }
        defer { HTTPStubs.removeStub(descriptor) }
        let api = HomeAssistantAPI(server: server)

        let result: Swift.Result<String, Error> = await withCheckedContinuation { continuation in
            api.connection.configuration.fetchAuthToken { continuation.resume(returning: $0) }
        }

        guard case let .failure(error) = result else {
            Issue.record("the token fetch succeeded without a token")
            return
        }
        #expect(error is HomeAssistantAPI.TokenFetchFailure)
    }
}
