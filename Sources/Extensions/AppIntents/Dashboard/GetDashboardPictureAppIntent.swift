import AppIntents
import Foundation
import Shared
import UniformTypeIdentifiers

/// Downloads a picture a dashboard shows: a camera's current frame, or the picture at a path of
/// the server (an entity's picture).
struct GetDashboardPictureAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get dashboard picture"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The camera to take a frame from. It wins over the path.
    @Parameter(title: "Camera")
    var cameraEntityId: String?

    /// An address on the server, such as an entity's `entity_picture`.
    @Parameter(title: "Path")
    var path: String?

    init() {}

    init(serverId: String, cameraEntityId: String?, path: String?) {
        self.serverId = serverId
        self.cameraEntityId = cameraEntityId
        self.path = path
    }

    func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        let data = try await AppIntentServerAPI.picture(on: server(), cameraEntityId: cameraEntityId, path: path)
        return .result(value: IntentFile(data: data, filename: "picture", type: .image))
    }
}
