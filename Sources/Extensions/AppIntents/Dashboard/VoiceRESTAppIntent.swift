import AppIntents
import Foundation
import Shared

/// Has a text-to-speech engine speak a sentence over the server's REST API, as the frontend's
/// "Try voice" does, or signs the server out of Home Assistant Cloud. Hands back the server's reply
/// as JSON: where the audio is served, or that it is done.
struct VoiceRESTAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Voice assistants REST"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// `POST`.
    @Parameter(title: "Method")
    var method: String

    /// The path under `/api/`: one of ``VoiceEndpoint``'s.
    @Parameter(title: "Path")
    var path: String

    /// What is sent, as JSON.
    @Parameter(title: "Body")
    var bodyJSON: String

    init() {}

    init(serverId: String, method: String, path: String, bodyJSON: String) {
        self.serverId = serverId
        self.method = method
        self.path = path
        self.bodyJSON = bodyJSON
    }

    /// What a request is sent to and with. One the pages do not send is refused: another path or
    /// method, or a body that is not what the endpoint is sent.
    static func request(
        method: String,
        path: String,
        bodyJSON: String
    ) throws -> (endpoint: VoiceEndpoint, body: [String: Any]) {
        guard let endpoint = VoiceEndpoint.endpoint(method: method, path: path),
              let data = bodyJSON.data(using: .utf8),
              let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              endpoint.allows(body: body) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return (endpoint, body)
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let request = try Self.request(method: method, path: path, bodyJSON: bodyJSON)
        let data = try await HomeAssistantRESTClient.send(
            server: server(),
            method: .post,
            path: request.endpoint.pathComponents,
            body: request.body
        )
        return .result(value: data.isEmpty ? "null" : String(decoding: data, as: UTF8.self))
    }
}
