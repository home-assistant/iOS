import Foundation

/// Where the server says a piece of media can be fetched from, and what it is.
public struct ResolvedMedia: Equatable, Sendable {
    public let url: String
    public let mimeType: String

    public init(url: String, mimeType: String) {
        self.url = url
        self.mimeType = mimeType
    }

    public init?(value: HADashboardValue) {
        guard let url = value["url"]?.stringValue else {
            return nil
        }
        self.init(url: url, mimeType: value["mime_type"]?.stringValue ?? "")
    }

    public var isImage: Bool {
        mimeType.hasPrefix("image/")
    }
}
