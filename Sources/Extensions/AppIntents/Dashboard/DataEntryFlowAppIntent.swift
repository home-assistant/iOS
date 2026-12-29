import AppIntents
import Foundation
import Shared

/// Runs a step of a data entry flow over the server's REST API, as the frontend does: starts a
/// config, options or repair flow, reads its step, answers it or stops it, and lists the handlers
/// that can be set up. Hands back the server's reply as JSON.
struct DataEntryFlowAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Data entry flow"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// `GET`, `POST` or `DELETE`.
    @Parameter(title: "Method")
    var method: String

    /// The path under `/api/`, with its query: one of ``DataEntryFlowEndpoint``'s.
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

    /// The header the frontend sends its own address in, which an integration that signs in
    /// elsewhere (OAuth) sends the user back to.
    static let frontendBaseHeader = "HA-Frontend-Base"

    /// The address a server's frontend is reached at, without a path: what `HA-Frontend-Base` holds.
    static func frontendBase(of url: URL) -> String? {
        var components = URLComponents()
        components.scheme = url.scheme
        components.host = url.host
        components.port = url.port
        return components.url?.absoluteString
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let request = DataEntryFlowEndpoint.request(method: method, path: path),
              let restMethod = HomeAssistantRESTClient.Method(rawValue: method) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        var body: [String: Any]?
        if restMethod == .post {
            guard let data = bodyJSON.data(using: .utf8),
                  let fields = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
            }
            body = fields
        }
        let server = try server()
        let headers = server.activeURLUsingLastKnownNetworkState().flatMap(Self.frontendBase(of:))
            .map { [Self.frontendBaseHeader: $0] } ?? [:]
        let data = try await HomeAssistantRESTClient.send(
            server: server,
            method: restMethod,
            path: request.components,
            query: request.query,
            body: body,
            headers: headers
        )
        return .result(value: data.isEmpty ? "null" : String(decoding: data, as: UTF8.self))
    }
}
