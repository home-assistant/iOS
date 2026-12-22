import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared

/// A server installed in `Current` whose connection answers the dashboards' commands from a table,
/// for tests that run a dashboard's request end to end: the client, its App Intent and the
/// transport.
///
/// Installing it assigns `Current.servers` and the API cache, so a suite using it runs under
/// `.isolatedEnvironment` or `.sharedState`.
struct DashboardTestServer {
    let server: Server
    let connection: WidgetStubConnection

    /// The client of the dashboards for this server.
    @MainActor
    var client: DashboardServerClient {
        DashboardServerClient(server: server)
    }

    /// The data of the last request sent as `command`.
    func sentData(_ command: DashboardServerCommand) -> [String: Any]? {
        sentData(named: command.rawValue)
    }

    /// The data of the last request sent by this name, such as `call_service`.
    func sentData(named command: String) -> [String: Any]? {
        connection.sent.last(where: { $0.type.command == command })?.data
    }

    /// The commands sent so far, in order.
    var sentCommands: [String] {
        connection.sentCommands
    }

    /// - Parameters:
    ///   - replies: what each command (by its WebSocket name) is answered with; any other command
    ///     is refused.
    ///   - events: what each subscription (by its WebSocket name) sends once it is made; any other
    ///     subscription is refused.
    ///   - serverInfo: the server's settings, such as its address.
    static func install(
        replies: [String: Any] = [:],
        events: [String: [Any]] = [:],
        serverInfo: ServerInfo = .fake()
    ) -> DashboardTestServer {
        install(respond: { request in
            replies[request.type.command].map { .success(HAData(value: $0)) } ?? .failure(widgetStubUnexpected)
        }, events: events, serverInfo: serverInfo)
    }

    /// Installs a server whose connection answers every command with `respond`.
    static func install(
        respond: @escaping WidgetStubConnection.Responder,
        events: [String: [Any]] = [:],
        serverInfo: ServerInfo = .fake()
    ) -> DashboardTestServer {
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: serverInfo)
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond, subscriptions: { request in
            guard let messages = events[request.type.command] else {
                return (.failure(widgetStubUnexpected), [])
            }
            return (.success(.empty), messages.map { HAData(value: $0) })
        })
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return DashboardTestServer(server: server, connection: connection)
    }

    /// A server the app knows but has no address for, so it has no connection to send anything on.
    static func installUnreachable() -> Server {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: nil, for: .external)
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: info)
        Current.servers = servers
        return server
    }
}
