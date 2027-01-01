import Foundation

/// What the watch reads from a camera's HLS playlists when it downloads the stream itself: the
/// variant to follow, its initialization section and its whole segments.
///
/// Home Assistant serves low-latency HLS, whose media playlist also lists the parts of each segment
/// (`#EXT-X-PART`). Only the whole segments are taken: each one, after the initialization section,
/// is a file the system's player plays on its own.
public struct WatchCameraHLSPlaylist: Equatable {
    /// Where the initialization section is, from `#EXT-X-MAP`.
    public let initializationURL: URL?
    /// The whole segments, oldest first.
    public let segmentURLs: [URL]

    public init(initializationURL: URL?, segmentURLs: [URL]) {
        self.initializationURL = initializationURL
        self.segmentURLs = segmentURLs
    }

    /// Reads a media playlist, resolving what it names against where it was read from.
    public init(media text: String, url: URL) {
        var initializationURL: URL?
        var segmentURLs: [URL] = []
        for line in Self.lines(of: text) {
            if line.hasPrefix("#EXT-X-MAP:") {
                initializationURL = Self.attribute("URI", in: line).flatMap { Self.resolve($0, against: url) }
            } else if !line.hasPrefix("#"), let segment = Self.resolve(line, against: url) {
                segmentURLs.append(segment)
            }
        }
        self.init(initializationURL: initializationURL, segmentURLs: segmentURLs)
    }

    /// The media playlist a multivariant playlist leads to: its first variant, which is the only one
    /// Home Assistant offers.
    public static func variantURL(multivariant text: String, url: URL) -> URL? {
        lines(of: text).first { !$0.hasPrefix("#") }.flatMap { resolve($0, against: url) }
    }

    /// The segments of `playlist` not played yet, given those that were. The first time, only the
    /// newest: the stream is live, and what came before it is already past.
    public static func newSegments(in playlist: WatchCameraHLSPlaylist, after played: Set<URL>) -> [URL] {
        guard !played.isEmpty else {
            return playlist.segmentURLs.last.map { [$0] } ?? []
        }
        return playlist.segmentURLs.filter { !played.contains($0) }
    }

    private static func lines(of text: String) -> [String] {
        text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// The quoted value of `name` in a tag's attribute list.
    private static func attribute(_ name: String, in line: String) -> String? {
        guard let range = line.range(of: "\(name)=\"") else { return nil }
        let rest = line[range.upperBound...]
        return rest.firstIndex(of: "\"").map { String(rest[..<$0]) }
    }

    private static func resolve(_ reference: String, against url: URL) -> URL? {
        URL(string: reference, relativeTo: url)?.absoluteURL
    }
}
