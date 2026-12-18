import Foundation

struct NativeAudioQueueItem: Codable, Equatable {
    struct Resource: Codable, Equatable {
        let url: URL
        let mimeType: String
        let expiresAt: TimeInterval?

        enum CodingKeys: String, CodingKey {
            case url
            case mimeType = "mime_type"
            case expiresAt = "expires_at"
        }

        func validate() throws {
            let normalizedMIME = mimeType.lowercased()
            guard ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
                  url.host?.isEmpty == false,
                  url.user == nil,
                  url.password == nil,
                  url.fragment == nil,
                  normalizedMIME.hasPrefix("audio/") ||
                  ["application/vnd.apple.mpegurl", "application/x-mpegurl"].contains(normalizedMIME),
                  expiresAt?.isFinite != false else {
                throw NativeAudioQueueError.invalidResource
            }
        }

        func isExpired(at date: Date) -> Bool {
            expiresAt.map { $0 <= date.timeIntervalSince1970 } ?? false
        }
    }

    let id: String
    let title: String
    let artist: String?
    let album: String?
    var resource: Resource?

    func validate() throws {
        guard !id.isEmpty else {
            throw NativeAudioQueueError.invalidQueue
        }
        try resource?.validate()
    }
}
