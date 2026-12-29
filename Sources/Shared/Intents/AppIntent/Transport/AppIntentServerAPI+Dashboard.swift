import Foundation
import HAKit
import HANetworking
#if !os(watchOS)
import Alamofire
import HAKit_PromiseKit
import PromiseKit
#endif

/// What the native dashboards ask of a server, for the App Intents that carry each request.
///
/// These commands only exist on the WebSocket, which watchOS cannot open (see
/// ``AppIntentServerAPI``), so there they fail rather than fall back to REST.
public extension AppIntentServerAPI {
    /// How long a dashboard's request is given before it is given up on.
    private static var dashboardRequestTimeout: TimeInterval { 30 }

    /// Sends one command and hands back the server's reply as JSON text.
    ///
    /// - Parameters:
    ///   - data: the command's own fields, beside its type.
    ///   - timeout: how long the reply is waited for, when the command can take longer than the
    ///     others (the Supervisor installing an app).
    static func reply(
        to command: DashboardServerCommand,
        on server: Server,
        data: [String: Any] = [:],
        timeout: TimeInterval? = nil
    ) async throws -> String {
        #if os(watchOS)
        throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        #else
        try await jsonText(from: send(command, on: server, data: data, timeout: timeout))
        #endif
    }

    /// The ids of every entity of a server, in the order the server holds their states, as a
    /// JSON list.
    ///
    /// It is the order the frontend walks entities in, which is the order a generated dashboard
    /// lists them in. Only the ids are handed back: the states themselves are followed elsewhere.
    static func entityOrder(on server: Server) async throws -> String {
        #if os(watchOS)
        throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        #else
        guard case let .array(states) = try await send(.states, on: server, data: [:]) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let entityIds: [String] = states.compactMap { try? $0.decode("entity_id") }
        return try jsonText(from: .primitive(entityIds))
        #endif
    }

    #if !os(watchOS)
    /// The request a command is sent as. A change is not sent again after a reconnection, which
    /// could make it twice (see ``DashboardServerCommand/changesServer``).
    static func request(for command: DashboardServerCommand, data: [String: Any]) -> HARequest {
        HARequest(type: .webSocket(command.rawValue), data: data, shouldRetry: !command.changesServer(fields: data))
    }

    static func send(
        _ command: DashboardServerCommand,
        on server: Server,
        data: [String: Any],
        timeout: TimeInterval? = nil
    ) async throws -> HAData {
        guard let connection = Current.api(for: server)?.connection else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        }
        // HAKit numbers its messages as they are sent, and the server drops a command whose
        // number is not higher than the one before it: sends are kept to one thread.
        let request = await MainActor.run {
            connection.send(Self.request(for: command, data: data))
        }
        do {
            return try await request.promise.asyncValue(timeout: timeout ?? dashboardRequestTimeout)
        } catch {
            request.cancel()
            throw error
        }
    }
    #endif

    /// Performs `domain.service` on what `target` names, with `data`.
    ///
    /// - Parameters:
    ///   - target: the `target` mapping of an action: `entity_id`, `device_id`, `area_id`,
    ///     `floor_id` or `label_id`.
    ///   - data: the action's own data.
    static func performAction(
        on server: Server,
        domain: String,
        service: String,
        target: [String: Any],
        data: [String: Any]
    ) async throws {
        // An action's data may name what it acts on directly, which is the form both transports
        // take: the target's keys go beside the data's own.
        _ = try await callAction(
            server: server,
            domain: domain,
            service: service,
            data: data.merging(target) { _, target in target },
            returnResponse: false
        )
    }

    /// Downloads a picture the server serves, signed in as the app is: a camera's current frame, or
    /// the picture at a path of the server (an entity's `entity_picture`).
    ///
    /// - Parameters:
    ///   - cameraEntityId: the camera to take a frame from. It wins over `path`.
    ///   - path: an address on the server, such as `/api/image/serve/abc/512x512`, or the full
    ///     address of a picture on another site.
    static func picture(on server: Server, cameraEntityId: String?, path: String?) async throws -> Data {
        #if os(watchOS)
        throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        #else
        guard let api = Current.api(for: server) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        }
        let url: URL?
        if let cameraEntityId {
            url = await server.activeAPIURL()?.appendingPathComponent("camera_proxy/\(cameraEntityId)")
        } else if let path, let baseURL = await server.activeURL() {
            url = URL(string: path, relativeTo: baseURL)
        } else {
            url = nil
        }
        guard let url else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        // A picture on another site, as a card's `image` can name, is fetched as the frontend's
        // <img> does: without the server's credentials, which are the server's alone.
        if await !isServerOrigin(url, serverURL: server.activeURL()) {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard (response as? HTTPURLResponse).map({ (200 ..< 300).contains($0.statusCode) }) ?? false else {
                throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
            }
            return data
        }
        return try await withCheckedThrowingContinuation { continuation in
            api.manager.request(url).validate().responseData { response in
                continuation.resume(with: response.result.mapError { $0 as Error })
            }
        }
        #endif
    }

    /// Whether an address is on the server itself: the same scheme, host and port. Only those are
    /// fetched signed in, through the session that rewrites addresses to the server's.
    static func isServerOrigin(_ url: URL, serverURL: URL?) -> Bool {
        guard let serverURL else {
            return false
        }
        return url.baseIsEqual(to: serverURL)
    }

    #if !os(watchOS)
    /// A reply as JSON text, whatever its shape: a mapping, a list or a single value.
    static func jsonText(from reply: HAData) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: jsonObject(from: reply), options: [.fragmentsAllowed])
        return String(decoding: data, as: UTF8.self)
    }

    private static func jsonObject(from reply: HAData) -> Any {
        switch reply {
        case let .dictionary(dictionary):
            return dictionary
        case let .array(array):
            return array.map(jsonObject(from:))
        case let .primitive(value):
            return value
        case .empty:
            return NSNull()
        }
    }
    #endif
}
