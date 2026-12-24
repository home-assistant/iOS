import AppIntents
import Foundation
import Shared

/// Reads, writes or deletes the stored configuration of an automation, a script or a scene over
/// the server's REST API, as the frontend does. Hands back the server's reply as JSON.
///
/// What it writes is never logged from here: a trigger can hold a webhook's id, which is a secret.
struct AutomationsRESTAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Automations REST"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// `GET`, `POST` or `DELETE`.
    @Parameter(title: "Method")
    var method: String

    /// The path under `/api/`: one of ``AutomationsEndpoint``'s.
    @Parameter(title: "Path")
    var path: String

    /// The configuration a `POST` writes, as JSON.
    @Parameter(title: "Body")
    var bodyJSON: String?

    init() {}

    init(serverId: String, method: String, path: String, bodyJSON: String? = nil) {
        self.serverId = serverId
        self.method = method
        self.path = path
        self.bodyJSON = bodyJSON
    }

    /// What a request is sent with. One the editors do not send is refused: a configuration is
    /// written whole, as an object, and nothing is read or deleted with a body.
    static func body(for method: HomeAssistantRESTClient.Method, bodyJSON: String?) throws -> [String: Any]? {
        guard method == .post else {
            guard bodyJSON == nil else {
                throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
            }
            return nil
        }
        guard let data = bodyJSON?.data(using: .utf8),
              let fields = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return fields
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let request = AutomationsEndpoint.request(method: method, path: path) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let data = try await HomeAssistantRESTClient.send(
            server: server(),
            method: request.method,
            path: request.components,
            body: Self.body(for: request.method, bodyJSON: bodyJSON)
        )
        return .result(value: data.isEmpty ? "null" : String(decoding: data, as: UTF8.self))
    }
}
