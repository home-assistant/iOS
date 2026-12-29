import AppIntents
import Foundation
import Shared

/// Sends what the system's pages and the developer tools send over the server's REST API, as the
/// frontend does: reads Home Assistant Core's log file or a log the Supervisor keeps, sets what is
/// recorded as an entity's state, lists the events something listens to, uploads a backup and
/// deletes an integration's entry. Hands back the server's reply as it came: a log's text, or JSON.
struct SystemPagesRESTAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "System pages REST"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// `GET`, `POST` or `DELETE`.
    @Parameter(title: "Method")
    var method: String

    /// The path from `/api/` on, with its query: one of ``SystemPagesEndpoint``'s.
    @Parameter(title: "Path")
    var path: String

    /// What a `POST` is sent with, as JSON.
    @Parameter(title: "Body")
    var bodyJSON: String

    /// The backup an upload sends, read from where it is on this device.
    @Parameter(title: "File")
    var file: IntentFile?

    /// The file's MIME type.
    @Parameter(title: "Content type")
    var contentType: String?

    init() {}

    init(
        serverId: String,
        method: String,
        path: String,
        bodyJSON: String,
        file: IntentFile? = nil,
        contentType: String? = nil
    ) {
        self.serverId = serverId
        self.method = method
        self.path = path
        self.bodyJSON = bodyJSON
        self.file = file
        self.contentType = contentType
    }

    /// A server storing a backup in several places answers once it is in all of them.
    static let uploadTimeout: TimeInterval = 60 * 60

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

    /// The file an endpoint is sent: a backup on this device for its upload, and nothing for any
    /// other. `nil` when what was handed is not that.
    static func upload(
        for endpoint: SystemPagesEndpoint,
        file: IntentFile?,
        contentType: String?
    ) -> HomeAssistantRESTClient.FormUpload?? {
        guard endpoint.takesFile else {
            return file == nil && contentType == nil ? .some(nil) : nil
        }
        guard let file, let url = file.fileURL, contentType == SystemPagesEndpoint.backupContentType else {
            return nil
        }
        return HomeAssistantRESTClient.FormUpload(
            file: url,
            fileName: file.filename,
            contentType: SystemPagesEndpoint.backupContentType
        )
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let request = SystemPagesEndpoint.request(method: method, path: path),
              let restMethod = HomeAssistantRESTClient.Method(rawValue: method),
              let body = Self.body(for: request.endpoint, bodyJSON: bodyJSON),
              let upload = Self.upload(for: request.endpoint, file: file, contentType: contentType) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let data = if let upload {
            try await HomeAssistantRESTClient.upload(
                upload,
                server: server(),
                path: request.components,
                query: request.query,
                timeout: Self.uploadTimeout
            )
        } else {
            try await HomeAssistantRESTClient.send(
                server: server(),
                method: restMethod,
                path: request.components,
                query: request.query,
                body: body
            )
        }
        return .result(
            value: data.isEmpty && !request.endpoint.answersText ? "null" : String(decoding: data, as: UTF8.self)
        )
    }
}
