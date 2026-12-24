import AppIntents
import Foundation
import Shared

/// Sends what the system's pages and the developer tools send over the server's REST API, as the
/// frontend does: reads Home Assistant Core's log file or a log the Supervisor keeps, and sets
/// what is recorded as an entity's state. Hands back the server's reply as it came: a log's text,
/// or JSON.
struct SystemPagesRESTAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "System pages REST"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// `GET` or `POST`.
    @Parameter(title: "Method")
    var method: String

    /// The path from `/api/` on, with its query: one of ``SystemPagesEndpoint``'s.
    @Parameter(title: "Path")
    var path: String

    /// What a `POST` is sent with, as JSON.
    @Parameter(title: "Body")
    var bodyJSON: String

    init() {}

    init(serverId: String, method: String, path: String, bodyJSON: String) {
        self.serverId = serverId
        self.method = method
        self.path = path
        self.bodyJSON = bodyJSON
    }

    /// What an endpoint is sent as its body: nothing for a log, and for a state the state as text
    /// with its attributes, and nothing else. `nil` when what was handed is not that.
    static func body(for endpoint: SystemPagesEndpoint, bodyJSON: String) -> [String: Any]?? {
        guard endpoint == .setState else {
            return .some(nil)
        }
        guard let fields = (try? JSONSerialization.jsonObject(with: Data(bodyJSON.utf8))) as? [String: Any],
              Set(fields.keys) == SystemPagesEndpoint.stateFields, fields["state"] is String,
              fields["attributes"] is [String: Any] else {
            return nil
        }
        return fields
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let request = SystemPagesEndpoint.request(method: method, path: path),
              let restMethod = HomeAssistantRESTClient.Method(rawValue: method),
              let body = Self.body(for: request.endpoint, bodyJSON: bodyJSON) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let data = try await HomeAssistantRESTClient.send(
            server: server(),
            method: restMethod,
            path: request.components,
            query: request.query,
            body: body
        )
        return .result(
            value: data.isEmpty && !request.endpoint.answersText ? "null" : String(decoding: data, as: UTF8.self)
        )
    }
}
