import Foundation
import HAKit

/// The server operations the dashboards' App Intents need, in what the Apple TV has: the server's
/// connection for commands, and `URLSession` for pictures.
///
/// It has the entry points of the iPhone app's `AppIntentServerAPI`, so that an intent is written
/// once and runs in both.
public enum AppIntentServerAPI {
    /// Sends one command and hands back the server's reply as JSON text.
    ///
    /// - Parameter data: the command's own fields, beside its type.
    public static func reply(
        to command: DashboardServerCommand,
        on server: Server,
        data: [String: Any] = [:]
    ) async throws -> String {
        // A change is not sent again after a reconnection, which could make it twice.
        let request = HARequest(type: .webSocket(command.rawValue), data: data, shouldRetry: !command.changesServer)
        return try await jsonText(from: send(request, on: server))
    }

    /// The ids of every entity of a server, in the order the server holds their states, as a JSON
    /// list: the order the frontend walks entities in.
    public static func entityOrder(on server: Server) async throws -> String {
        let request = HARequest(type: .webSocket(DashboardServerCommand.states.rawValue))
        guard case let .array(states) = try await send(request, on: server) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let entityIds: [String] = states.compactMap { try? $0.decode("entity_id") }
        return try jsonText(from: .primitive(entityIds))
    }

    /// Performs `domain.service` on what `target` names, with `data`.
    public static func performAction(
        on server: Server,
        domain: String,
        service: String,
        target: [String: Any],
        data: [String: Any]
    ) async throws {
        _ = try await send(
            HARequest(
                type: .callService,
                data: ["domain": domain, "service": service, "target": target, "service_data": data],
                shouldRetry: false
            ),
            on: server
        )
    }

    /// Downloads a picture the server serves, signed in: a camera's current frame, or the picture at
    /// a path of the server. One on another site is fetched without the server's credentials.
    public static func picture(on server: Server, cameraEntityId: String?, path: String?) async throws -> Data {
        guard let baseURL = server.activeURL,
              let url = cameraEntityId.map({ baseURL.appendingPathComponent("api/camera_proxy/\($0)") })
              ?? path.flatMap({ URL(string: $0, relativeTo: baseURL)?.absoluteURL }) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let isOrigin = isOrigin(of: url, baseURL)
        let request = isOrigin ? try await server.signedRequest(for: url) : URLRequest(url: url)
        let session = isOrigin ? server.http.urlSession : .shared
        let (data, response) = try await session.data(for: request)
        guard let status = (response as? HTTPURLResponse)?.statusCode, (200 ..< 300).contains(status) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return data
    }

    /// Whether an address is on the server itself: the same scheme, host and port.
    static func isOrigin(of url: URL, _ serverURL: URL) -> Bool {
        func port(_ url: URL) -> Int? {
            url.port ?? (url.scheme?.lowercased() == "https" ? 443 : 80)
        }
        return url.scheme?.lowercased() == serverURL.scheme?.lowercased()
            && url.host?.lowercased() == serverURL.host?.lowercased()
            && port(url) == port(serverURL)
    }

    private static func send(_ request: HARequest, on server: Server) async throws -> HAData {
        try await PendingRequest().value(of: request, on: server.connection)
    }

    private static func jsonText(from reply: HAData) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: jsonObject(from: reply), options: [.fragmentsAllowed])
        return String(decoding: data, as: UTF8.self)
    }

    private static func jsonObject(from reply: HAData) -> Any {
        switch reply {
        case let .dictionary(dictionary): dictionary
        case let .array(array): array.map(jsonObject(from:))
        case let .primitive(value): value
        case .empty: NSNull()
        }
    }
}
