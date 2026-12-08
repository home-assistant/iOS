import Foundation
import HAKit_Mocks
@testable import Shared

/// Fake servers that only know a closed loopback port, so nothing a test starts can reach a real
/// Home Assistant, and their APIs talk to a mock connection.
enum LoopbackServers {
    static let url = URL(string: "http://127.0.0.1:9")!

    /// A server manager holding `count` loopback servers, named "Loopback 0", "Loopback 1", …
    static func manager(count: Int = 1) -> FakeServerManager {
        let servers = FakeServerManager(initial: 0)
        for index in 0 ..< count {
            var info = ServerInfo.fake()
            info.remoteName = "Loopback \(index)"
            info.connection.set(address: url, for: .external)
            servers.add(identifier: .init(rawValue: "loopback-\(index)"), serverInfo: info)
        }
        return servers
    }

    /// Runs `body` with `Current.servers` holding `count` loopback servers, each with a cached API on a
    /// mock connection; then drops the APIs (and anything left pending on their connections) and puts
    /// the previous servers back. Callers swap `Current`, so their suite carries `.sharedState`.
    static func with<T>(
        count: Int = 1,
        _ body: (FakeServerManager, [HAMockConnection]) async throws -> T
    ) async rethrows -> T {
        let previous = Current.servers
        let servers = manager(count: count)
        let connections = servers.all.map { server in
            let api = HomeAssistantAPI(server: server)
            let connection = HAMockConnection()
            api.connection = connection
            Current.setCachedApi(api, for: server.identifier)
            return connection
        }
        Current.servers = servers
        defer {
            for connection in connections {
                connection.pendingRequests.removeAll()
                connection.pendingSubscriptions.removeAll()
            }
            Current.resetAPICache(for: servers.all.map(\.identifier))
            Current.servers = previous
        }
        return try await body(servers, connections)
    }
}
