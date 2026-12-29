import AppIntents
import Foundation
import Shared

/// Reads the text the Supervisor keeps of an app over the server's REST API, as the frontend does:
/// its changelog and its documentation. Hands the text back as it came.
struct AppsRESTAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Apps REST"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The path under `/api/`: one of ``AppsRESTEndpoint``'s.
    @Parameter(title: "Path")
    var path: String

    init() {}

    init(serverId: String, path: String) {
        self.serverId = serverId
        self.path = path
    }

    /// The parts of the path a request is sent to. A path the pages do not read is refused.
    static func components(path: String) throws -> [String] {
        guard let (endpoint, slug) = AppsRESTEndpoint.endpoint(path: path) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return endpoint.components(slug: slug)
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let data = try await HomeAssistantRESTClient.send(
            server: server(),
            method: .get,
            path: Self.components(path: path)
        )
        return .result(value: String(decoding: data, as: UTF8.self))
    }
}
