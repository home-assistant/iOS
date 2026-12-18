/// What picking an item in the media browser does: the frontend's `_mediaPicked`.
public enum MediaPick: Equatable, Sendable {
    /// The player plays it, by the `play_media` action with these fields.
    case playOnEntity(entityId: String, data: [String: HADashboardValue])
    /// A camera's stream, shown as the camera's details.
    case showCamera(entityId: String)
    /// Played here, from the address the server resolves it to.
    case resolveAndPlayHere(contentId: String)

    private static let ttsPrefix = "media-source://tts/"
    private static let cameraPrefix = "media-source://camera/"

    public init(item: MediaBrowseItem, player: MediaBrowsePlayer) {
        switch player {
        case let .entity(entityId):
            var data: [String: HADashboardValue] = [
                "media_content_id": .string(item.contentId),
                "media_content_type": .string(item.contentType),
            ]
            // A spoken message interrupts what plays, as the frontend asks for it.
            if item.contentId.hasPrefix(Self.ttsPrefix) {
                data["announce"] = .bool(true)
            }
            self = .playOnEntity(entityId: entityId, data: data)
        case .thisDevice:
            if item.contentId.hasPrefix(Self.cameraPrefix) {
                self = .showCamera(entityId: String(item.contentId.dropFirst(Self.cameraPrefix.count)))
            } else {
                self = .resolveAndPlayHere(contentId: item.contentId)
            }
        }
    }
}
