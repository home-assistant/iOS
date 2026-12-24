import AVFoundation
import LiveKitWebRTC
import Shared

/// The TV's end of a camera's WebRTC stream: it only ever receives.
///
/// The iPhone app's `WebRTCClient` is over a build of WebRTC that has no tvOS version. This one is over
/// LiveKit's, whose types have another prefix, and has no microphone to look after.
final class TVCameraPeer: NSObject {
    enum Event {
        case localCandidate(LKRTCIceCandidate)
        /// The camera's first picture is there. That the two ends are connected does not say so: a camera may
        /// have nothing to send that the TV can show.
        case started
        case failed
    }

    private static let factory: LKRTCPeerConnectionFactory = {
        LKRTCInitializeSSL()
        // Sound comes out as that of a film does, and nothing is recorded.
        let audio = LKRTCAudioSessionConfiguration.webRTC()
        audio.category = AVAudioSession.Category.playback.rawValue
        audio.mode = AVAudioSession.Mode.moviePlayback.rawValue
        audio.categoryOptions = []
        audio.inputNumberOfChannels = 0
        LKRTCAudioSessionConfiguration.setWebRTC(audio)
        return LKRTCPeerConnectionFactory(
            encoderFactory: LKRTCDefaultVideoEncoderFactory(),
            decoderFactory: LKRTCDefaultVideoDecoderFactory()
        )
    }()

    let events: AsyncStream<Event>
    private let sendEvent: AsyncStream<Event>.Continuation
    private let connection: LKRTCPeerConnection
    private var dataChannel: LKRTCDataChannel?
    @MainActor private weak var renderer: (any LKRTCVideoRenderer)?
    @MainActor private var videoTrack: LKRTCVideoTrack?
    private let firstFrame: TVCameraFirstFrame

    /// - Returns: `nil` when WebRTC cannot make a connection of the configuration.
    init?(configuration: TVCameraClientConfiguration) {
        let settings = LKRTCConfiguration()
        settings.sdpSemantics = .unifiedPlan
        settings.bundlePolicy = .maxBundle
        settings.continualGatheringPolicy = .gatherContinually
        settings.iceServers = configuration.iceServers.map {
            LKRTCIceServer(urlStrings: $0.urls, username: $0.username, credential: $0.credential)
        }
        let constraints = LKRTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: nil)
        guard let connection = Self.factory.peerConnection(with: settings, constraints: constraints, delegate: nil) else {
            return nil
        }
        self.connection = connection
        let (events, sendEvent) = AsyncStream<Event>.makeStream()
        self.events = events
        self.sendEvent = sendEvent
        self.firstFrame = TVCameraFirstFrame { sendEvent.yield(.started) }
        super.init()
        connection.delegate = self
        for kind in [LKRTCRtpMediaType.audio, .video] {
            let receiving = LKRTCRtpTransceiverInit()
            receiving.direction = .recvOnly
            connection.addTransceiver(of: kind, init: receiving)
        }
        if let label = configuration.dataChannel {
            self.dataChannel = connection.dataChannel(forLabel: label, configuration: LKRTCDataChannelConfiguration())
        }
    }

    /// Makes the offer the camera answers.
    func makeOffer() async throws -> String {
        let constraints = LKRTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: nil)
        let offer = try await connection.offer(for: constraints)
        try await connection.setLocalDescription(offer)
        // Read back rather than used as made: it has the candidates found by now.
        return connection.localDescription?.sdp ?? offer.sdp
    }

    func accept(answer: String) async throws {
        try await connection.setRemoteDescription(LKRTCSessionDescription(type: .answer, sdp: answer))
        // Where a camera answers with its video in another place, this is the track that carries it.
        await adopt(connection.transceivers.compactMap { $0.receiver.track as? LKRTCVideoTrack }.first)
    }

    func add(candidate: String, mid: String?, lineIndex: Int32) async throws {
        try await connection.add(LKRTCIceCandidate(sdp: candidate, sdpMLineIndex: lineIndex, sdpMid: mid))
    }

    @MainActor func render(to renderer: any LKRTCVideoRenderer) {
        self.renderer = renderer
        videoTrack?.add(renderer)
    }

    @MainActor private func adopt(_ track: LKRTCVideoTrack?) {
        guard let track, track !== videoTrack else {
            return
        }
        videoTrack?.remove(firstFrame)
        track.add(firstFrame)
        if let renderer {
            videoTrack?.remove(renderer)
            track.add(renderer)
        }
        videoTrack = track
    }

    func close() {
        connection.close()
        sendEvent.finish()
    }
}

extension TVCameraPeer: LKRTCPeerConnectionDelegate {
    func peerConnection(_ peerConnection: LKRTCPeerConnection, didChange newState: LKRTCIceConnectionState) {
        if newState == .failed {
            sendEvent.yield(.failed)
        }
    }

    func peerConnection(_ peerConnection: LKRTCPeerConnection, didGenerate candidate: LKRTCIceCandidate) {
        sendEvent.yield(.localCandidate(candidate))
    }

    func peerConnection(_: LKRTCPeerConnection, didStartReceivingOn transceiver: LKRTCRtpTransceiver) {
        guard let track = transceiver.receiver.track as? LKRTCVideoTrack else {
            return
        }
        Task { @MainActor in adopt(track) }
    }

    // What the protocol asks for and a stream that is only watched has no use for.
    func peerConnection(_: LKRTCPeerConnection, didChange _: LKRTCSignalingState) {}
    func peerConnection(_: LKRTCPeerConnection, didAdd _: LKRTCMediaStream) {}
    func peerConnection(_: LKRTCPeerConnection, didRemove _: LKRTCMediaStream) {}
    func peerConnectionShouldNegotiate(_: LKRTCPeerConnection) {}
    func peerConnection(_: LKRTCPeerConnection, didChange _: LKRTCIceGatheringState) {}
    func peerConnection(_: LKRTCPeerConnection, didRemove _: [LKRTCIceCandidate]) {}
    func peerConnection(_: LKRTCPeerConnection, didOpen _: LKRTCDataChannel) {}
}
