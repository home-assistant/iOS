import AVFoundation
import Foundation
import Shared

/// Plays a camera's HLS stream that the app downloads itself, for a server the system's player
/// cannot reach on its own: one behind a client certificate or a security exception.
///
/// On the phone the app fetches such a stream for the player through `AVAssetResourceLoader`, which
/// watchOS does not have. So the watch reads the playlist, downloads each new segment with its own
/// requests (`ServerRequestPerformer`, which presents the certificate), and queues it for the player
/// as a file of its own: the initialization section followed by the segment. The picture runs about
/// a segment behind the camera: when more than one is waiting, the older ones are skipped.
@MainActor
final class WatchCameraDownloadedHLSPlayer {
    let player = AVQueuePlayer()

    private let server: Server
    private let multivariantURL: URL
    private let directory: URL
    private var played: Set<URL> = []
    private var files: [ObjectIdentifier: URL] = [:]

    /// Where the segments are written while they play. One camera plays at a time, so what is there
    /// when a stream starts was left by one the app did not get to stop.
    private static let parentDirectory = FileManager.default.temporaryDirectory
        .appendingPathComponent("CameraSegments", isDirectory: true)

    /// How many segments may wait behind the one playing before the oldest are skipped.
    private static let maximumWaiting = 1

    init(server: Server, multivariantURL: URL) {
        self.server = server
        self.multivariantURL = multivariantURL
        self.directory = Self.parentDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        player.actionAtItemEnd = .advance
    }

    /// Follows the stream until the task is cancelled, or throws once it can't.
    func run() async throws {
        try? FileManager.default.removeItem(at: Self.parentDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let multivariant = try await text(at: multivariantURL)
        guard let mediaURL = WatchCameraHLSPlaylist.variantURL(multivariant: multivariant, url: multivariantURL) else {
            throw WatchCameraStream.StreamError.noHLSAvailable
        }
        var initialization: Data?
        var failures = 0
        while !Task.isCancelled {
            do {
                let playlist = try await WatchCameraHLSPlaylist(media: text(at: mediaURL), url: mediaURL)
                if initialization == nil, let url = playlist.initializationURL {
                    initialization = try await data(at: url)
                }
                if let initialization {
                    for url in WatchCameraHLSPlaylist.newSegments(in: playlist, after: played) {
                        try await enqueue(initialization + data(at: url))
                        played.insert(url)
                    }
                }
                failures = 0
            } catch {
                guard !Task.isCancelled else { return }
                failures += 1
                guard failures < WatchCameraStream.failureLimit else { throw error }
            }
            releaseFinishedFiles()
            try await Task.sleep(nanoseconds: UInt64(WatchCameraStream.playlistInterval * 1_000_000_000))
        }
    }

    func stop() {
        player.pause()
        player.removeAllItems()
        files.removeAll()
        try? FileManager.default.removeItem(at: directory)
    }

    private func enqueue(_ segment: Data) throws {
        let file = directory.appendingPathComponent("\(UUID().uuidString).mp4")
        try segment.write(to: file)
        let item = AVPlayerItem(url: file)
        files[ObjectIdentifier(item)] = file
        player.insert(item, after: nil)
        // Live, not complete: a player that fell behind catches up by skipping what it has not
        // played yet, as the system's player does with the same stream.
        while player.items().count > 1 + Self.maximumWaiting {
            player.advanceToNextItem()
        }
        // The player stops when it runs out of segments, and has to be told to go on.
        if player.timeControlStatus != .playing {
            player.play()
        }
    }

    /// Deletes the files of the segments the player is done with.
    private func releaseFinishedFiles() {
        let queued = Set(player.items().map(ObjectIdentifier.init))
        for (item, file) in files where !queued.contains(item) {
            try? FileManager.default.removeItem(at: file)
            files[item] = nil
        }
    }

    private func text(at url: URL) async throws -> String {
        try await String(decoding: data(at: url), as: UTF8.self)
    }

    /// The stream's paths carry the server's own token, so the requests need no other.
    private func data(at url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        request.setValue(HomeAssistantAPI.userAgent, forHTTPHeaderField: "User-Agent")
        let (data, response) = try await ServerRequestPerformer.perform(request, server: server, allowsRelay: false)
        guard (200 ..< 300).contains(response.statusCode) else {
            throw WatchCameraStream.StreamError.noHLSAvailable
        }
        return data
    }
}
