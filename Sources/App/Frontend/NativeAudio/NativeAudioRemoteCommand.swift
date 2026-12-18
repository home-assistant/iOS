import Foundation

struct NativeAudioRemoteCommand {
    private struct Header: Decodable {
        let commandID: String
        let channelID: String
        let sessionID: String
        let expectedRevision: Int
        let expiresAt: Double
        let type: String

        enum CodingKeys: String, CodingKey {
            case commandID = "command_id", channelID = "channel_id", sessionID = "session_id"
            case expectedRevision = "expected_revision", expiresAt = "expires_at"
            case type
        }
    }

    let id: String
    let sessionID: String
    let revision: Int
    let expiresAt: Double
    let request: NativeAudioRequest

    init(_ data: [String: Any], channelID: String, now: Date, serverBaseURL: URL? = nil) throws {
        let header = try JSONDecoder().decode(
            Header.self, from: JSONSerialization.data(withJSONObject: data)
        )
        guard header.channelID == channelID else { throw NativeAudioPlayer.Failure(code: "invalid_channel") }
        guard !header.commandID.isEmpty, header.commandID.count <= 64,
              !header.sessionID.isEmpty, header.expectedRevision >= 1 else {
            throw NativeAudioRequest.Failure.invalidRequest
        }
        guard header.expiresAt.isFinite, header.expiresAt > now.timeIntervalSince1970,
              header.expiresAt <= now.timeIntervalSince1970 + 15 else {
            throw NativeAudioPlayer.Failure(code: "expired_command")
        }
        guard [
            "pause", "resume", "stop", "next", "previous", "select", "seek", "volume",
            "play_media", "queue/append", "queue/remove", "queue/reorder", "queue/resource",
        ].contains(header.type), var payload = data["payload"] as? [String: Any] else {
            throw NativeAudioRequest.Failure.unsupportedCommand
        }
        if header.type == "play_media", var item = payload["item"] as? [String: Any],
           var resource = item["resource"] as? [String: Any], let pathValue = resource["server_path"] {
            guard let path = pathValue as? String, resource["url"] == nil,
                  path.hasPrefix("/"), !path.hasPrefix("//"), !path.contains("\\"),
                  let parts = URLComponents(string: path), parts.scheme == nil, parts.host == nil,
                  parts.user == nil, parts.password == nil, parts.fragment == nil,
                  let base = serverBaseURL, base.user == nil, base.password == nil,
                  let origin = NativeAudioOrigin(url: base),
                  let url = URL(string: path, relativeTo: base)?.absoluteURL,
                  NativeAudioOrigin(url: url) == origin else {
                throw NativeAudioRequest.Failure.invalidRequest
            }
            resource.removeValue(forKey: "server_path")
            resource["url"] = url.absoluteString
            item["resource"] = resource
            payload["item"] = item
        }
        payload["session_id"] = header.sessionID
        payload["expected_revision"] = header.expectedRevision
        self.id = header.commandID
        self.sessionID = header.sessionID
        self.revision = header.expectedRevision
        self.expiresAt = header.expiresAt
        self.request = try NativeAudioRequest(data: JSONSerialization.data(withJSONObject: [
            "version": 1, "type": header.type, "payload": payload,
        ]))
    }
}
