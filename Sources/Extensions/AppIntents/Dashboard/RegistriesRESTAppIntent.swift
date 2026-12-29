import AppIntents
import Foundation
import Shared

/// Sends what the registries' pages send over the server's REST API, as the frontend does: deletes
/// or reloads an integration's entry, and uploads the picture of an area or a person. Hands back
/// the server's reply as JSON.
struct RegistriesRESTAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Registries REST"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// `POST` or `DELETE`.
    @Parameter(title: "Method")
    var method: String

    /// The path under `/api/`: one of ``RegistriesEndpoint``'s.
    @Parameter(title: "Path")
    var path: String

    /// The picture an upload sends, as the `file` part of its form. Its bytes travel here, not in
    /// JSON.
    @Parameter(title: "File")
    var file: IntentFile?

    /// The picture's MIME type: one of ``RegistriesImageContentType``'s.
    @Parameter(title: "Content type")
    var contentType: String?

    init() {}

    init(serverId: String, method: String, path: String, file: IntentFile? = nil, contentType: String? = nil) {
        self.serverId = serverId
        self.method = method
        self.path = path
        self.file = file
        self.contentType = contentType
    }

    /// The largest picture sent: the server refuses more (`image_upload`'s 10 MB).
    static let maximumUploadSize = 10 * 1024 * 1024

    /// What is sent to a path, or `nil` for anything the pages do not send: an endpoint that takes
    /// a file is sent one of a kind the server takes and a size it takes, and no other is sent any.
    static func upload(
        for endpoint: RegistriesEndpoint,
        file: IntentFile?,
        contentType: String?
    ) -> Result<HomeAssistantRESTClient.FormFile?, RegistriesRESTRefusal> {
        guard endpoint.takesFile else {
            return file == nil && contentType == nil ? .success(nil) : .failure(.unexpectedFile)
        }
        guard let file, let type = contentType.flatMap(RegistriesImageContentType.init(rawValue:)),
              !file.data.isEmpty, file.data.count <= maximumUploadSize else {
            return .failure(.invalidFile)
        }
        return .success(HomeAssistantRESTClient.FormFile(
            data: file.data,
            fileName: file.filename,
            contentType: type.rawValue
        ))
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let request = RegistriesEndpoint.request(method: method, path: path),
              let restMethod = HomeAssistantRESTClient.Method(rawValue: method),
              case let .success(upload) = Self.upload(for: request.endpoint, file: file, contentType: contentType) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        let data = try await HomeAssistantRESTClient.send(
            server: server(),
            method: restMethod,
            path: request.components,
            file: upload
        )
        return .result(value: data.isEmpty ? "null" : String(decoding: data, as: UTF8.self))
    }
}
