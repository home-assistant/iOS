import Foundation
import Shared

/// Where the server says a picture of its media library can be fetched from: one picked from the media
/// browser, or uploaded for behind a dashboard.
struct TVMediaAddress {
    /// Sends one of the media browser's commands with its fields as JSON, and hands back the reply as JSON.
    let send: (_ command: DashboardServerCommand, _ dataJSON: String) async throws -> String?

    init(send: @escaping (_ command: DashboardServerCommand, _ dataJSON: String) async throws -> String?) {
        self.send = send
    }

    init(serverId: String) {
        self.init { command, dataJSON in
            try await BrowseMediaAppIntent(serverId: serverId, command: command, dataJSON: dataJSON).perform().value
        }
    }

    /// - Parameter contentId: `media-source://…`
    /// - Returns: `nil` when the server does not have it, or did not answer.
    func resolve(_ contentId: String) async -> String? {
        guard let data = try? JSONEncoder().encode(["media_content_id": contentId]),
              let reply = try? await send(.resolveMediaSource, String(decoding: data, as: UTF8.self)) else {
            return nil
        }
        return HADashboardValue(jsonText: reply).flatMap(ResolvedMedia.init(value:))?.url
    }
}
