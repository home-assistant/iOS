#if !os(macOS)
import AVFoundation
import Combine
import Foundation
import HAKit
import MediaPlayer
import Shared
import UIKit

/// Plays a camera for CarPlay.
///
/// CarPlay shows video over AirPlay and draws the player itself, so there is no view here: it follows
/// the `AVPlayer` of the app's active now playing session, which has to allow external playback.
final class CarPlayCameraPlayer {
    enum Command {
        case play
        case pause
        case togglePlayPause
        case stop
    }

    /// What it takes to play a camera again from another source.
    private struct Request {
        let camera: CarPlayCamera
        let server: Server
        let api: HomeAssistantAPI
        let artwork: UIImage?
    }

    /// Starting a stream makes the server connect to the camera first, which can take a while.
    private static let streamRequestTimeout: TimeInterval = 20
    private static let liveOffset: TimeInterval = 2

    /// The player of the last camera that was selected, on whichever tab: CarPlay shows one at a time.
    private weak static var current: CarPlayCameraPlayer?

    var onFailure: ((CarPlayOperationError) -> Void)?

    /// Whether a camera is starting, playing or paused.
    var isActive: Bool {
        attempt != nil
    }

    /// Both are made anew for each camera. CarPlay opens its video player when it sees playback start,
    /// which it doesn't when a player that is already playing moves on to another stream: the card then
    /// shows a spinner forever.
    private(set) var player: AVPlayer?
    private var nowPlayingSession: MPNowPlayingSession?

    private let audioSession: CarPlayCameraAudioSession
    private let makeBridge: (Server, String) -> CarPlayCameraLiveBridging
    private var bridge: CarPlayCameraLiveBridging?
    private var fallbackTask: Task<Void, Never>?
    /// The asset does not retain its resource loader delegate.
    private var assetLoader: CameraHLSAssetLoader?
    private var itemObservation: AnyCancellable?
    private var holdsAudioSession = false
    /// The camera being started or played. Whatever an earlier one still had to finish is ignored.
    private var attempt: UUID?

    init(
        audioSession: CarPlayCameraAudioSession = .system,
        makeBridge: @escaping (Server, String) -> CarPlayCameraLiveBridging = {
            CarPlayCameraLiveBridge(haServer: $0, cameraEntityId: $1)
        }
    ) {
        self.audioSession = audioSession
        self.makeBridge = makeBridge
    }

    @MainActor
    func play(_ camera: CarPlayCamera, artwork: UIImage?) async throws {
        stop()
        if Self.current !== self {
            Self.current?.stop()
            Self.current = self
        }

        guard let server = Current.servers.server(forServerIdentifier: camera.serverId) else {
            throw CarPlayOperationError.missingServer(id: camera.serverId)
        }
        guard let api = Current.api(for: server) else {
            throw CarPlayOperationError.noConnection
        }

        let attempt = UUID()
        self.attempt = attempt
        do {
            try await start(
                Request(camera: camera, server: server, api: api, artwork: artwork),
                attempt: attempt
            )
        } catch {
            if self.attempt == attempt {
                stop()
            }
            throw error
        }
    }

    @MainActor
    private func start(_ request: Request, attempt: UUID) async throws {
        let bridge = makeBridge(request.server, request.camera.entityId)
        self.bridge = bridge
        bridge.onFailure = { [weak self] in self?.fallBackToServerStream(request, after: $0) }

        // The player opens at once and waits for the video itself, so the driver isn't left with a card
        // that is loading.
        let bridgeURL = try? await bridge.start()
        try check(attempt)
        await activateAudioSession()
        try check(attempt)

        if let bridgeURL, self.bridge === bridge {
            open(AVURLAsset(url: bridgeURL), for: request)
        } else {
            let (asset, loader) = try await serverAsset(for: request)
            try check(attempt)
            assetLoader = loader
            open(asset, for: request)
        }
    }

    private func check(_ attempt: UUID) throws {
        guard self.attempt == attempt else { throw CancellationError() }
    }

    /// Call on the main queue.
    func stop() {
        attempt = nil
        fallbackTask?.cancel()
        fallbackTask = nil
        bridge?.stop()
        bridge = nil
        itemObservation = nil
        assetLoader = nil
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        if let center = nowPlayingSession?.remoteCommandCenter {
            [center.playCommand, center.pauseCommand, center.togglePlayPauseCommand, center.stopCommand]
                .forEach { $0.removeTarget(nil) }
        }
        nowPlayingSession = nil
        releaseAudioSession()
    }

    func handle(_ command: Command) -> MPRemoteCommandHandlerStatus {
        guard let player else { return .noActionableNowPlayingItem }
        let isPaused = player.timeControlStatus == .paused
        switch command {
        case .play where isPaused, .togglePlayPause where isPaused:
            // Continue at the live edge, not where it was paused.
            CameraHLSPlaybackRecovery.resumeAtLiveEdge(player)
        case .play:
            break
        case .pause, .togglePlayPause:
            player.pause()
        case .stop:
            stop()
        }
        return .success
    }

    // MARK: - Playback

    private func open(_ asset: AVURLAsset, for request: Request) {
        Current.Log.info("CarPlay plays \(request.camera.entityId), from the phone: \(bridge != nil)")
        let player = AVPlayer(playerItem: item(with: asset, for: request))
        player.allowsExternalPlayback = true
        player.usesExternalPlaybackWhileExternalScreenIsActive = true
        player.isMuted = bridge == nil
        let session = MPNowPlayingSession(players: [player])
        session.automaticallyPublishesNowPlayingInfo = true
        addCommands(to: session.remoteCommandCenter)
        self.player = player
        nowPlayingSession = session

        player.play()
        session.becomeActiveIfPossible(completion: nil)
    }

    private func item(with asset: AVURLAsset, for request: Request) -> AVPlayerItem {
        let item = AVPlayerItem(asset: asset)
        item.nowPlayingInfo = nowPlayingInfo(for: request)
        // Stay as close to live as the stream allows, at the cost of more stalls on a bad connection.
        item.configuredTimeOffsetFromLive = CMTime(seconds: Self.liveOffset, preferredTimescale: 600)
        item.automaticallyPreservesTimeOffsetFromLive = true
        item.preferredForwardBufferDuration = 1
        itemObservation = item.publisher(for: \.status)
            .filter { $0 == .failed }
            .receive(on: DispatchQueue.main)
            .sink { [weak self, weak item] _ in self?.itemDidFail(item?.error, for: request) }
        return item
    }

    private func itemDidFail(_ error: Error?, for request: Request) {
        if bridge != nil {
            fallBackToServerStream(request, after: error)
        } else {
            fail(.resolve(underlying: error, server: request.server))
        }
    }

    private func fail(_ error: CarPlayOperationError) {
        stop()
        onFailure?(error)
    }

    private func nowPlayingInfo(for request: Request) -> [String: Any] {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: request.camera.name,
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.video.rawValue,
        ]
        info[MPMediaItemPropertyArtwork] = request.artwork.map { artwork in
            MPMediaItemArtwork(boundsSize: artwork.size) { _ in artwork }
        }
        return info
    }

    private func addCommands(to center: MPRemoteCommandCenter) {
        center.playCommand.addTarget { [weak self] _ in self?.handle(.play) ?? .commandFailed }
        center.pauseCommand.addTarget { [weak self] _ in self?.handle(.pause) ?? .commandFailed }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in self?.handle(.togglePlayPause) ?? .commandFailed }
        center.stopCommand.addTarget { [weak self] _ in self?.handle(.stop) ?? .commandFailed }
    }

    /// Off the main queue, as it can take a second and the bridge needs that queue to connect meanwhile.
    ///
    /// A failure doesn't stop playback: `AVPlayer` activates the session itself when it starts.
    @MainActor
    private func activateAudioSession() async {
        await Task.detached { [audioSession] in
            do {
                try audioSession.activate()
            } catch {
                Current.Log.error("CarPlay failed to activate the camera audio session: \(error)")
            }
        }.value
        holdsAudioSession = true
        // Everything stopped meanwhile. Another camera that started instead needs the session too.
        if attempt == nil {
            releaseAudioSession()
        }
    }

    private func releaseAudioSession() {
        guard holdsAudioSession else { return }
        holdsAudioSession = false
        do {
            try audioSession.deactivate()
        } catch {
            Current.Log.error("CarPlay failed to release the camera audio session: \(error)")
        }
    }

    // MARK: - Home Assistant's own stream

    /// Goes on with Home Assistant's own HLS stream when the camera can't be played over WebRTC, or the
    /// display can't load the video from the phone.
    private func fallBackToServerStream(_ request: Request, after error: Error?) {
        let reason = error.map { $0 as NSError }
        Current.Log.info(
            "CarPlay camera \(request.camera.entityId) falls back to the server's stream: \(reason?.domain ?? "unknown") \(reason?.code ?? 0)"
        )
        bridge?.stop()
        bridge = nil
        // Without a player yet, `play` finds out itself that the bridge is gone.
        guard let player else { return }
        itemObservation = nil
        fallbackTask = Task { @MainActor [weak self] in
            do {
                guard let (asset, loader) = try await self?.serverAsset(for: request) else { return }
                guard let self, !Task.isCancelled else { return }
                assetLoader = loader
                // Like the stream from the phone, which has no sound.
                player.isMuted = true
                player.replaceCurrentItem(with: item(with: asset, for: request))
                player.play()
            } catch {
                guard let self, !Task.isCancelled else { return }
                fail(.wrapping(error, server: request.server))
            }
        }
    }

    @MainActor
    private func serverAsset(for request: Request) async throws -> (AVURLAsset, CameraHLSAssetLoader?) {
        do {
            let url = try await serverStreamURL(for: request)
            return CameraHLSAssetLoader.asset(for: url, api: request.api)
        } catch {
            throw CarPlayOperationError.wrapping(error, server: request.server)
        }
    }

    /// Asks for the stream the way the frontend does: unlike the `stream_camera` webhook, the command
    /// answers with the reason when the server can't stream the camera.
    @MainActor
    private func serverStreamURL(for request: Request) async throws -> URL {
        let entityId = request.camera.entityId
        let command = HARequest(type: .webSocket("camera/stream"), data: ["entity_id": entityId, "format": "hls"])
        let response: HAData
        do {
            response = try await request.api.connection.send(command, timeout: Self.streamRequestTimeout)
        } catch let HAError.external(error) {
            Current.Log.error("CarPlay camera \(entityId) has no HLS stream: \(error.message)")
            throw CarPlayOperationError.noStream(entityId: entityId)
        }
        guard let baseURL = await request.server.activeURL() else {
            throw CameraStreamHLSView.StreamError.noActiveURL
        }
        return try CameraStreamHLSView.playlistURL(baseURL: baseURL, hlsPath: response.decode("url"))
    }
}
#endif
