import AVFoundation
import HAKit
import Shared

/// Plays a camera: over WebRTC where the server offers it, over HLS where it does not or it fails.
@MainActor
final class TVCameraModel: ObservableObject {
    enum State {
        case connecting
        case webRTC(TVCameraPeer)
        case hls(AVPlayer)
        /// It has no stream at all, or none that can be reached: all there is are its pictures.
        case picturesOnly
    }

    /// The ways a camera can be streamed, by the server's names for them.
    enum StreamType: String {
        case webRTC = "web_rtc"
        case hls
        case unknown
    }

    @Published private(set) var state: State = .connecting

    private let server: Server
    private let entityId: String
    private var subscription: HACancellable?

    /// How long WebRTC gets to come up before HLS is tried.
    private static let connectionTimeout: Duration = .seconds(12)
    private static let retryDelay: Duration = .seconds(2)
    /// How long the server gets to answer a question about the camera.
    private static let requestTimeout: Duration = .seconds(10)
    /// A stream that failed is asked for once more: the server may have ended it for being unwatched.
    private static let hlsAttempts = 2

    init(server: Server, entityId: String) {
        self.server = server
        self.entityId = entityId
    }

    /// Plays the camera for as long as the task runs.
    func run() async {
        defer { stop() }
        let types = await streamTypes()
        while !Task.isCancelled, types.contains(.webRTC) {
            do {
                // Returns when a stream that was up is lost, which is then set up again.
                try await playOverWebRTC()
            } catch {
                Current.Log.error("Camera \(entityId) does not play over WebRTC: \(error)")
                break
            }
            state = .connecting
            try? await Task.sleep(for: Self.retryDelay)
        }
        guard !Task.isCancelled else {
            return
        }
        for _ in 0 ..< Self.hlsAttempts where types.contains(.hls) {
            guard let url = await hlsURL() else {
                break
            }
            await playOverHLS(url)
            guard !Task.isCancelled else {
                return
            }
            state = .connecting
        }
        state = .picturesOnly
    }

    /// Returns when the stream is over, which a live one only is when it failed.
    private func playOverHLS(_ url: URL) async {
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.play()
        state = .hls(player)
        await TVCameraPlayback.follow(item, of: player)
        player.pause()
        if !Task.isCancelled {
            Current.Log.error("Camera \(entityId) does not play over HLS: \(String(describing: item.error))")
        }
    }

    private func stop() {
        subscription?.cancel()
        subscription = nil
        switch state {
        case let .webRTC(peer): peer.close()
        case let .hls(player): player.pause()
        case .connecting, .picturesOnly: break
        }
    }

    // MARK: - WebRTC

    private func playOverWebRTC() async throws {
        let configuration = try await TVCameraClientConfiguration(data: request("camera/webrtc/get_client_config"))
        guard let peer = TVCameraPeer(configuration: configuration) else {
            throw TVCameraError.noConnection
        }
        defer {
            subscription?.cancel()
            subscription = nil
            peer.close()
        }
        let offer = try await peer.makeOffer()
        let (signals, sendSignal) = AsyncStream<TVCameraSignal>.makeStream()
        subscription = server.connection.subscribe(
            to: HARequest(type: .webSocket("camera/webrtc/offer"), data: ["entity_id": entityId, "offer": offer]),
            initiated: { result in
                if case let .failure(error) = result {
                    sendSignal.yield(.error(message: error.localizedDescription))
                }
            },
            handler: { _, data in
                sendSignal.yield(TVCameraSignal(data: data))
            }
        )
        try await withThrowingTaskGroup(of: Void.self) { group in
            let candidates = TVCameraCandidateSender()
            group.addTask { try await self.follow(signals, peer: peer, candidates: candidates) }
            group.addTask { try await self.follow(peer, candidates: candidates) }
            group.addTask {
                try await Task.sleep(for: Self.connectionTimeout)
                guard await self.isPlaying else {
                    throw TVCameraError.timedOut
                }
                // Up in time: from here the stream decides when this ends.
                try await Task.sleep(for: .seconds(60 * 60 * 24))
            }
            defer { group.cancelAll() }
            _ = try await group.next()
        }
    }

    private var isPlaying: Bool {
        if case .webRTC = state {
            return true
        }
        return false
    }

    /// Carries out what the server says of the stream.
    private func follow(
        _ signals: AsyncStream<TVCameraSignal>,
        peer: TVCameraPeer,
        candidates: TVCameraCandidateSender
    ) async throws {
        for await signal in signals {
            switch signal {
            case let .session(id):
                candidates.begin { [weak self] candidate in
                    self?.send(candidate, session: id)
                }
            case let .answer(sdp):
                try await peer.accept(answer: sdp)
            case let .candidate(sdp, mid, lineIndex):
                // One the connection cannot use is no reason to give up on the others.
                try? await peer.add(candidate: sdp, mid: mid, lineIndex: lineIndex)
            case let .error(message):
                throw TVCameraError.refused(message)
            case .unknown:
                break
            }
        }
        try Task.checkCancellation()
    }

    /// Follows the TV's end of the stream, until it is lost.
    private func follow(_ peer: TVCameraPeer, candidates: TVCameraCandidateSender) async throws {
        for await event in peer.events {
            switch event {
            case let .localCandidate(candidate):
                candidates.add([
                    "candidate": candidate.sdp,
                    "sdpMid": candidate.sdpMid ?? "0",
                    "sdpMLineIndex": candidate.sdpMLineIndex,
                ])
            case .started:
                state = .webRTC(peer)
            case .failed:
                guard isPlaying else {
                    throw TVCameraError.noConnection
                }
                return
            }
        }
        try Task.checkCancellation()
    }

    private func send(_ candidate: [String: Any], session: String) {
        server.connection.send(HARequest(type: .webSocket("camera/webrtc/candidate"), data: [
            "entity_id": entityId,
            "session_id": session,
            "candidate": candidate,
        ])) { _ in }
    }

    // MARK: - Asking the server

    private func streamTypes() async -> [StreamType] {
        guard let data = try? await request("camera/capabilities") else {
            return []
        }
        let types: [String] = data.decode("frontend_stream_types", fallback: [])
        return types.map { StreamType(rawValue: $0) ?? .unknown }
    }

    private func hlsURL() async -> URL? {
        guard let data = try? await request("camera/stream", ["format": "hls"]) else {
            return nil
        }
        let path: String = data.decode("url", fallback: "")
        return path.isEmpty ? nil : URL(string: path, relativeTo: server.activeURL)
    }

    private func request(_ command: String, _ data: [String: Any] = [:]) async throws -> HAData {
        let request = HARequest(
            type: .webSocket(command),
            data: data.merging(["entity_id": entityId]) { $1 }
        )
        return try await PendingRequest(timeout: Self.requestTimeout).value(of: request, on: server.connection)
    }
}
