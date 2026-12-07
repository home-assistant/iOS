import Foundation
import HAKit
import Shared
import SwiftUI
import WebRTC

enum WebRTCSignalType: String {
    case session
    case answer
    case candidate
    case error
    case unknown

    init(_ raw: String) {
        self = WebRTCSignalType(rawValue: raw) ?? .unknown
    }
}

final class WebRTCViewPlayerViewModel: ObservableObject {
    enum Constants: String {
        case clientConfig = "camera/webrtc/get_client_config"
        case offer = "camera/webrtc/offer"
        case candidate = "camera/webrtc/candidate"
    }

    /// How long to wait for the first rendered frame before giving up so callers can fall back
    /// to HLS instead of showing a spinner forever (e.g. remote connections that need TURN, or a
    /// camera whose video codec the bundled WebRTC build has no decoder for).
    ///
    /// Generous, because it is the whole negotiation being measured: gathering relay candidates
    /// over cellular and checking them takes the better part of ten seconds on a healthy 5G link,
    /// and cutting that short sends a camera that would have played to a lesser stream.
    private static let connectionTimeout: TimeInterval = 25

    /// How long a dropped connection is given to mend itself before the stream is rebuilt.
    ///
    /// WebRTC re-checks its candidates after a brief interruption and often recovers on its own,
    /// so an immediate rebuild would throw away a stream that was coming back. A connection lost
    /// because the phone actually moved between networks — cellular to Wi-Fi and back — never
    /// returns on its own, and sitting on it is what leaves a frozen picture until the player is
    /// reopened.
    private static let disconnectedGracePeriod: TimeInterval = 5

    /// How many times a broken connection is rebuilt before the player gives up and cascades to the
    /// next streaming method. The frontend restarts ICE on the same peer connection; core mints a
    /// session per offer, so the app starts a fresh one instead — the effect is the same, another
    /// pass at gathering candidates before anything is declared unplayable. Reaching a connected
    /// state resets the count, so a long watch isn't limited by an interruption it recovered from.
    private static let maxConnectionRetries = 2

    /// How long a signaling command may go unanswered before the socket carrying it is treated as
    /// dead.
    ///
    /// `HAConnectionState` cannot answer this on its own: a socket whose network was taken away
    /// still reports itself ready, because nothing has tried to use it since, and HAKit needs some
    /// forty-five seconds to find out. Device logs show this command answered in 43ms on a working
    /// connection and never on a dead one, so silence this long is not slowness — it is the socket
    /// having gone without saying so.
    private static let signalingStallTimeout: TimeInterval = 8

    /// How long the stream waits for a server connection that is down before giving up on it.
    ///
    /// Long, because it is HAKit's own reconnect being waited on: device logs show it takes some
    /// forty-five seconds to notice a socket died with the network under it, and failing sooner
    /// would cascade to a stream that needs exactly the same socket. Bounded all the same, so a
    /// server that is simply unreachable reports that instead of spinning forever.
    private static let connectionWaitTimeout: TimeInterval = 60

    /// Mirrors `HIDDEN_CLEANUP_DELAY` in the frontend player: a stream gets this long out of sight
    /// before coming back to the foreground counts as needing a fresh one.
    private static let backgroundTeardownDelay: TimeInterval = 60

    /// How long the microphone connection is kept, muted, after talking stops, so talking again
    /// picks up at once instead of connecting the microphone from scratch.
    private static let microphoneHoldDuration: TimeInterval = 60

    private static let privateCandidateHoldDuration: TimeInterval = 3

    private static let standInTimeoutExtension: TimeInterval = 35

    struct Timing {
        var connectionTimeout: TimeInterval
        var disconnectedGracePeriod: TimeInterval
        var signalingStallTimeout: TimeInterval
        var connectionWaitTimeout: TimeInterval
        var backgroundTeardownDelay: TimeInterval
        var microphoneHoldDuration: TimeInterval = WebRTCViewPlayerViewModel.microphoneHoldDuration
        var privateCandidateHoldDuration: TimeInterval = WebRTCViewPlayerViewModel.privateCandidateHoldDuration
        var standInTimeoutExtension: TimeInterval = WebRTCViewPlayerViewModel.standInTimeoutExtension

        static let production = Timing(
            connectionTimeout: WebRTCViewPlayerViewModel.connectionTimeout,
            disconnectedGracePeriod: WebRTCViewPlayerViewModel.disconnectedGracePeriod,
            signalingStallTimeout: WebRTCViewPlayerViewModel.signalingStallTimeout,
            connectionWaitTimeout: WebRTCViewPlayerViewModel.connectionWaitTimeout,
            backgroundTeardownDelay: WebRTCViewPlayerViewModel.backgroundTeardownDelay
        )
    }

    var webRTCClient: WebRTCStreamClient?
    private var sessionId: String?
    private var pendingCandidates: [RTCIceCandidate] = []
    private var candidateStaging: WebRTCRemoteCandidateStaging?
    private var heldCandidates: [RTCIceCandidate] = []
    private var heldCandidatesWorkItem: DispatchWorkItem?
    private var offerSubscription: HACancellable?
    private var timeoutWorkItem: DispatchWorkItem?
    private var disconnectRecoveryWorkItem: DispatchWorkItem?
    /// Holds an attempt back while the server's WebSocket is down, so signaling is never sent into
    /// a socket that cannot answer it.
    private var connectionGate: WebRTCServerConnectionGate?
    private var connectionWaitWorkItem: DispatchWorkItem?
    private var signalingStallWorkItem: DispatchWorkItem?
    /// Set once a signaling command has gone unanswered, so the next attempt waits for a connection
    /// that has genuinely been re-established rather than believing the stale one.
    private var didStallOnSignaling = false
    /// Regenerated on every start/teardown so async setup steps (config fetch, offer creation)
    /// from a previous attempt are ignored instead of resurrecting a torn-down connection.
    private var connectionToken = UUID()
    private var connectionRetries = 0
    private weak var renderer: RTCVideoRenderer?
    /// Set while the player is meant to be streaming — between `start()` and `stop()` — so the
    /// scene-phase hooks know whether there is anything to suspend or resume.
    private var isActive = false
    private var backgroundedAt: Date?
    private let server: Server
    private let cameraEntityId: String
    private let makeClient: (WebRTCClientConfiguration) -> WebRTCStreamClient
    private let makeMicrophoneSession: (Server, String) -> CameraMicrophoneSessionProtocol
    private let timing: Timing
    /// The microphone runs on its own sendonly peer connection next to the playback one. A single
    /// connection carrying both directions, the way the frontend player does it, reaches ICE
    /// connected but delivers no audio to the camera.
    private var microphoneSession: CameraMicrophoneSessionProtocol?
    /// Hangs up a microphone that stopped talking once the hold runs out.
    private var microphoneReleaseWorkItem: DispatchWorkItem?

    @Published var failureReason: String?
    @Published var showLoader: Bool = true
    @Published var isMuted: Bool = true
    @Published var isWebRTCUnsupported: Bool = false
    /// Whether the camera can take audio from the microphone, from `camera/capabilities`.
    @Published var isTalkbackSupported: Bool
    @Published private(set) var talkbackState: WebRTCTalkbackState = .idle
    @Published private(set) var talkbackError: String?
    /// Set when the stream can't be established (offer rejected, signaling error, ICE failure or
    /// timeout), so the in-app player can cascade to the next streaming method.
    @Published var didFail: Bool = false

    var hasStandIn = false

    /// Invoked on offer rejection, signaling error, ICE failure or timeout. Used by the
    /// notification extension to fall back; the SwiftUI player leaves it `nil` and observes the
    /// published properties instead.
    var onFailure: (() -> Void)?

    init(
        server: Server,
        cameraEntityId: String,
        supportsTalkback: Bool = false,
        makeClient: @escaping (WebRTCClientConfiguration) -> WebRTCStreamClient = { WebRTCClient(configuration: $0) },
        makeMicrophoneSession: @escaping (Server, String) -> CameraMicrophoneSessionProtocol = {
            CameraMicrophoneSession(server: $0, cameraEntityId: $1)
        },
        timing: Timing = .production
    ) {
        self.server = server
        self.cameraEntityId = cameraEntityId
        self.isTalkbackSupported = supportsTalkback
        self.makeClient = makeClient
        self.makeMicrophoneSession = makeMicrophoneSession
        self.timing = timing
    }

    deinit {
        offerSubscription?.cancel()
        timeoutWorkItem?.cancel()
        disconnectRecoveryWorkItem?.cancel()
        connectionWaitWorkItem?.cancel()
        signalingStallWorkItem?.cancel()
        connectionGate?.cancel()
        microphoneReleaseWorkItem?.cancel()
        heldCandidatesWorkItem?.cancel()
        microphoneSession?.stop()
        webRTCClient?.closeConnection()
    }

    var isTalking: Bool {
        talkbackState == .talking
    }

    func toggleTalkback() {
        switch talkbackState {
        case .idle:
            startTalkback()
        case .connecting, .talking:
            stopTalkback()
        }
    }

    /// Stops talking. A connected microphone is muted and held for a while rather than hung up, so
    /// talking again is instant; one still connecting is hung up at once.
    func stopTalkback() {
        guard let session = microphoneSession, talkbackState != .idle else { return }
        talkbackState = .idle
        guard session.isConnected else {
            releaseMicrophone()
            return
        }
        session.setMicrophoneEnabled(false)
        Current.impactFeedback.impactOccurred(style: .soft)
        scheduleMicrophoneRelease()
    }

    /// Hangs up the microphone connection, talking or held. The app keeps the audio background mode,
    /// so a connection left up once the app is backgrounded would go on recording.
    func releaseMicrophone() {
        cancelMicrophoneRelease()
        guard let session = microphoneSession else { return }
        microphoneSession = nil
        talkbackState = .idle
        session.stop()
    }

    func toggleMute() {
        guard let webRTCClient else { return }
        if webRTCClient.isAudioMuted() {
            webRTCClient.unmuteAudio()
        } else {
            webRTCClient.muteAudio()
        }
        // Always get the final state from the client to ensure consistency
        isMuted = webRTCClient.isAudioMuted()
    }

    /// Registers the view that remote video frames should be rendered into. The peer connection is
    /// created asynchronously (after the client config is fetched), so the renderer is stored and
    /// attached once the connection exists.
    func attach(renderer: RTCVideoRenderer) {
        self.renderer = renderer
        webRTCClient?.renderRemoteVideo(to: renderer)
    }

    /// Called when the first frame is rendered.
    func handleVideoRendered() {
        cancelTimeout()
        showLoader = false
    }

    // MARK: - WebRTC

    func start() {
        isActive = true
        connectionRetries = 0
        didStallOnSignaling = false
        cancelTimeout()
        beginConnection()
    }

    func stop() {
        isActive = false
        backgroundedAt = nil
        releaseMicrophone()
        talkbackError = nil
        cancelTimeout()
        cancelDisconnectRecovery()
        tearDownConnection()
    }

    /// Follows the scene in and out of the foreground. Only a real trip to the background hangs up the
    /// microphone: the permission alert it raises on first use makes the scene `.inactive` too.
    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            handleAppForegrounded()
        case .background:
            releaseMicrophone()
            handleAppBackgrounded()
        case .inactive:
            handleAppBackgrounded()
        @unknown default:
            break
        }
    }

    /// Called when the app leaves the foreground. Nothing is torn down here: iOS keeps the app
    /// running for a short while, and a stream that survives a quick trip away should still be
    /// playing when the user comes back, as it is in the frontend.
    func handleAppBackgrounded() {
        guard isActive, backgroundedAt == nil else { return }
        backgroundedAt = Current.date()
    }

    /// Called when the app returns to the foreground, mirroring the frontend player's
    /// `visibilitychange` handling: a stream that outlived being hidden keeps playing, and one that
    /// did not is started again rather than leaving the last frame frozen on screen.
    func handleAppForegrounded() {
        guard isActive, let hiddenSince = backgroundedAt else { return }
        let hiddenDuration = Current.date().timeIntervalSince(hiddenSince)
        backgroundedAt = nil
        // A connection still being set up has no client yet; restarting would throw away an attempt
        // that is still in flight, which matters because `.inactive` also covers a passing overlay.
        guard let webRTCClient else { return }
        guard hiddenDuration >= timing.backgroundTeardownDelay || !webRTCClient.isConnectionAlive else { return }
        Current.Log.info("Restarting WebRTC stream for \(cameraEntityId) after \(Int(hiddenDuration))s hidden")
        start()
    }

    private func beginConnection() {
        cancelDisconnectRecovery()
        tearDownConnection()
        showLoader = true
        failureReason = nil
        didFail = false
        if Current.settingsStore.holdPrivateWebRTCCandidates, server.info.connection.activeURLType != .internal {
            candidateStaging = WebRTCRemoteCandidateStaging()
        }

        guard let api = Current.api(for: server) else {
            assertionFailure("API for server is nil")
            // Fail instead of returning silently so the player falls back rather than
            // leaving the loader spinning with no connection attempt.
            handleFailure(reason: nil)
            return
        }

        let token = connectionToken

        // Signaling only works over a live WebSocket, and after a network change that socket stays
        // dead for as long as HAKit takes to notice — commands sent meanwhile are answered by
        // nothing at all. Waiting for it here is what makes a stream survive moving between Wi-Fi
        // and cellular instead of spinning until it gives up on WebRTC entirely.
        let gate = WebRTCServerConnectionGate(connection: api.connection)
        connectionGate = gate
        scheduleConnectionWaitTimeout()
        gate.whenReady(requiringFreshConnection: didStallOnSignaling) { [weak self] isReady in
            guard let self, token == connectionToken else { return }
            cancelConnectionWait()
            connectionGate = nil
            guard isReady else {
                Current.Log.error("Server connection is unusable, cannot stream \(cameraEntityId) over WebRTC")
                handleFailure(reason: nil)
                return
            }
            fetchClientConfiguration(api: api, token: token)
        }
    }

    /// Starts the attempt proper, once the server is known to be reachable. The stream's time
    /// budget starts here rather than at `start()`: a wait on the connection is not the camera
    /// failing to answer, and charging it to the same clock is what cascaded a perfectly good
    /// camera to a lesser stream after a network change.
    private func fetchClientConfiguration(api: HomeAssistantAPI, token: UUID) {
        cancelTimeout()
        scheduleTimeout()
        scheduleSignalingStall(token: token)

        // Same flow as the frontend player: ask the server for the client configuration — the ICE
        // servers, including any user-configured TURN, and the data channel some cameras need —
        // before creating the peer connection.
        api.connection.send(.init(type: .webSocket(Constants.clientConfig.rawValue), data: [
            "entity_id": cameraEntityId,
        ])) { [weak self] result in
            DispatchQueue.main.async {
                guard let self, token == self.connectionToken else { return }
                self.cancelSignalingStall()
                switch result {
                case let .success(data):
                    self.startConnection(configuration: .init(data: data), api: api, token: token)
                case let .failure(error):
                    // Core guards this command with the same `require_webrtc_support` check as the
                    // offer, so a rejection here already tells us the camera has no WebRTC stream
                    // type. Cascading now beats sending an offer that is certain to be refused.
                    if Self.isWebRTCUnsupported(error: error) {
                        Current.Log.info("Camera \(self.cameraEntityId) does not support WebRTC")
                        self.isWebRTCUnsupported = true
                        self.handleFailure(reason: nil)
                        return
                    }
                    Current.Log.error(
                        "WebRTC client config fetch failed, using fallback: \(error.localizedDescription)"
                    )
                    self.startConnection(configuration: .fallback, api: api, token: token)
                }
            }
        }
    }

    private func startConnection(configuration: WebRTCClientConfiguration, api: HomeAssistantAPI, token: UUID) {
        guard token == connectionToken else { return }
        // The server answered, so whatever killed the last socket is behind us and a later attempt
        // has no reason to distrust the connection state again.
        didStallOnSignaling = false
        let client = makeClient(configuration)
        webRTCClient = client
        client.delegate = self
        if let renderer {
            client.renderRemoteVideo(to: renderer)
        }
        client.offer { [weak self] sdp in
            DispatchQueue.main.async {
                guard let self, token == self.connectionToken else { return }
                self.sendOffer(sdp, api: api)
            }
        }
    }

    private func sendOffer(_ sdp: String, api: HomeAssistantAPI) {
        offerSubscription = api.connection.subscribe(to: .init(type: .webSocket(Constants.offer.rawValue), data: [
            "entity_id": cameraEntityId,
            "offer": sdp,
        ]), initiated: { [weak self] result in
            switch result {
            case let .success(data):
                Current.Log.verbose("WebRTC offer sent successfully: \(data)")
            case let .failure(error):
                Current.Log.error("Failed to send WebRTC offer: \(error.localizedDescription)")
                if Self.isWebRTCUnsupported(error: error) {
                    self?.isWebRTCUnsupported = true
                }
                self?.handleFailure(reason: error.localizedDescription)
            }
        }, handler: { [weak self] _, data in
            guard let self else { return }
            guard let typeString: String = try? data.decode("type") else {
                assertionFailure("Failed to decode type from data")
                return
            }
            let type = WebRTCSignalType(typeString)
            switch type {
            case .session:
                handleSession(data)
            case .answer:
                handleAnswer(data)
            case .candidate:
                handleCandidate(data)
            case .error:
                handleErrorEvent(data)
            case .unknown:
                Current.Log.warning("Unknown WebRTC signal type: \(typeString)")
            }
        })
    }

    /// Whether an error from core means this camera has no WebRTC stream type at all, as opposed
    /// to a stream that could not be established. Core reports both from `camera/webrtc/*` under
    /// the same error code, so the message is what separates them.
    private static func isWebRTCUnsupported(error: Error) -> Bool {
        if let haError = error as? HAError, case let .external(external) = haError {
            return isWebRTCUnsupported(message: external.message)
        }
        return isWebRTCUnsupported(message: error.localizedDescription)
    }

    private static func isWebRTCUnsupported(message: String) -> Bool {
        message.contains("does not support WebRTC") || message.contains("frontend_stream_types")
    }

    private func startTalkback() {
        guard isActive, isTalkbackSupported else { return }
        talkbackError = nil

        // Still held from the last time: unmute it rather than connecting again.
        if let session = microphoneSession, session.isConnected {
            cancelMicrophoneRelease()
            session.setMicrophoneEnabled(true)
            Current.impactFeedback.impactOccurred(style: .rigid)
            talkbackState = .talking
            return
        }
        releaseMicrophone()

        let session = makeMicrophoneSession(server, cameraEntityId)
        microphoneSession = session
        talkbackState = .connecting
        session.onEnd = { [weak self, weak session] error in
            guard let self, let session, session === microphoneSession else { return }
            // A held microphone that drops needs no explanation; the next tap connects a new one.
            guard talkbackState != .idle else {
                cancelMicrophoneRelease()
                microphoneSession = nil
                return
            }
            Current.impactFeedback.notificationOccurred(.warning)
            endTalkback(with: error)
        }
        session.start { [weak self, weak session] result in
            guard let self, let session, session === microphoneSession else { return }
            // Same haptics as the microphone the frontend drives through `CameraMicrophoneBridge`.
            switch result {
            case .success:
                Current.impactFeedback.impactOccurred(style: .rigid)
                talkbackState = .talking
            case let .failure(error):
                Current.impactFeedback.notificationOccurred(.error)
                endTalkback(with: error)
            }
        }
    }

    private func scheduleMicrophoneRelease() {
        cancelMicrophoneRelease()
        let workItem = DispatchWorkItem { [weak self] in
            self?.releaseMicrophone()
        }
        microphoneReleaseWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + timing.microphoneHoldDuration, execute: workItem)
    }

    private func cancelMicrophoneRelease() {
        microphoneReleaseWorkItem?.cancel()
        microphoneReleaseWorkItem = nil
    }

    private func endTalkback(with error: CameraMicrophoneError) {
        cancelMicrophoneRelease()
        microphoneSession = nil
        talkbackState = .idle
        talkbackError = error.message
    }

    private func tearDownConnection() {
        connectionToken = UUID()
        cancelConnectionWait()
        cancelSignalingStall()
        connectionGate?.cancel()
        connectionGate = nil
        offerSubscription?.cancel()
        offerSubscription = nil
        webRTCClient?.closeConnection()
        webRTCClient = nil
        sessionId = nil
        pendingCandidates.removeAll()
        heldCandidatesWorkItem?.cancel()
        heldCandidatesWorkItem = nil
        heldCandidates.removeAll()
        candidateStaging = nil
    }

    private func scheduleTimeout(isExtension: Bool = false) {
        timeoutWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            guard showLoader, failureReason == nil else { return }
            if hasStandIn, !isExtension {
                Current.Log.info("WebRTC stream for \(cameraEntityId) has no frame yet, waiting longer behind HLS")
                scheduleTimeout(isExtension: true)
                return
            }
            Current.Log.error("WebRTC stream for \(cameraEntityId) timed out before first frame")
            handleFailure(reason: nil)
        }
        timeoutWorkItem = workItem
        let delay = isExtension ? timing.standInTimeoutExtension : timing.connectionTimeout
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }

    private func cancelTimeout() {
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
    }

    /// Bounds the wait on a server connection so an unreachable server ends in a reported failure
    /// rather than a loader that never resolves.
    private func scheduleConnectionWaitTimeout() {
        connectionWaitWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            connectionWaitWorkItem = nil
            Current.Log.error("Server connection never came back, giving up on \(cameraEntityId) over WebRTC")
            connectionGate?.cancel()
            connectionGate = nil
            handleFailure(reason: nil)
        }
        connectionWaitWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + timing.connectionWaitTimeout, execute: workItem)
    }

    private func cancelConnectionWait() {
        connectionWaitWorkItem?.cancel()
        connectionWaitWorkItem = nil
    }

    /// Watches a signaling command for the silence that means the socket underneath it is gone.
    private func scheduleSignalingStall(token: UUID) {
        signalingStallWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self, token == connectionToken else { return }
            signalingStallWorkItem = nil
            handleSignalingStall()
        }
        signalingStallWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + timing.signalingStallTimeout, execute: workItem)
    }

    private func cancelSignalingStall() {
        signalingStallWorkItem?.cancel()
        signalingStallWorkItem = nil
    }

    /// A signaling command went unanswered, so the socket is dead whatever it claims. Start over
    /// against a connection that has actually been re-established; cascading instead would only
    /// hand the next player the same dead socket.
    private func handleSignalingStall() {
        guard connectionRetries < Self.maxConnectionRetries else {
            Current.Log.error("Signaling for \(cameraEntityId) kept stalling, giving up on WebRTC")
            handleFailure(reason: nil)
            return
        }
        connectionRetries += 1
        didStallOnSignaling = true
        Current.Log.error("Signaling for \(cameraEntityId) went unanswered, waiting for a live connection")
        cancelTimeout()
        beginConnection()
    }

    /// Waits out a short interruption before rebuilding the stream, so WebRTC gets the chance to
    /// re-check its candidates and carry on. Scheduled once per interruption; reaching a connected
    /// state again cancels it.
    private func scheduleDisconnectRecovery() {
        guard disconnectRecoveryWorkItem == nil else { return }
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            disconnectRecoveryWorkItem = nil
            Current.Log.info("WebRTC stream for \(cameraEntityId) stayed disconnected, rebuilding it")
            handleConnectionFailure()
        }
        disconnectRecoveryWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + timing.disconnectedGracePeriod, execute: workItem)
    }

    private func cancelDisconnectRecovery() {
        disconnectRecoveryWorkItem?.cancel()
        disconnectRecoveryWorkItem = nil
    }

    /// A connection that broke gets rebuilt before the player gives up on WebRTC, the way the
    /// frontend restarts ICE instead of surrendering the stream on the first failure.
    private func handleConnectionFailure() {
        cancelDisconnectRecovery()
        guard connectionRetries < Self.maxConnectionRetries else {
            handleFailure(reason: nil)
            return
        }
        connectionRetries += 1
        Current.Log.info("WebRTC connection for \(cameraEntityId) failed, rebuilding it")
        // The rebuild arms its own timeout once the server answers, so a retry that waits on a
        // socket the network took away is not charged for the wait.
        cancelTimeout()
        beginConnection()
    }

    private func handleFailure(reason: String?) {
        cancelTimeout()
        cancelConnectionWait()
        showLoader = false
        if let reason {
            failureReason = reason
        }
        didFail = true
        onFailure?()
    }

    private func handleSession(_ data: HAData) {
        guard let sessionId: String = try? data.decode("session_id") else {
            assertionFailure("Failed to decode session_id from data")
            return
        }
        self.sessionId = sessionId
        for candidate in pendingCandidates {
            sendCandidate(candidate)
        }
        pendingCandidates.removeAll()
    }

    private func handleAnswer(_ data: HAData) {
        guard let answerSDP: String = try? data.decode("answer") else {
            assertionFailure("Failed to decode answer from data")
            return
        }
        let sdp = RTCSessionDescription(type: .answer, sdp: answerSDP)
        webRTCClient?.set(remoteSdp: sdp) { error in
            if let error {
                Current.Log.error("Failed to set remote SDP: \(error.localizedDescription)")
            }
        }
    }

    private func handleCandidate(_ data: HAData) {
        guard let candidate = WebRTCSignalingCandidate.remoteCandidate(from: data) else { return }
        Current.Log.info("WebRTC remote candidate: \(candidate.sdp)")
        let decision = candidateStaging?.decision(
            for: candidate.sdp,
            sdpMid: candidate.sdpMid,
            sdpMLineIndex: candidate.sdpMLineIndex
        ) ?? .add
        switch decision {
        case .add:
            addRemoteCandidate(candidate)
        case .hold:
            heldCandidates.append(candidate)
            scheduleHeldCandidatesRelease()
        case .drop:
            break
        }
    }

    private func addRemoteCandidate(_ candidate: RTCIceCandidate) {
        webRTCClient?.set(remoteCandidate: candidate) { error in
            if let error {
                Current.Log.error("Failed to add remote candidate: \(error.localizedDescription)")
            }
        }
    }

    private func scheduleHeldCandidatesRelease() {
        guard heldCandidatesWorkItem == nil else { return }
        let workItem = DispatchWorkItem { [weak self] in
            self?.releaseHeldCandidates()
        }
        heldCandidatesWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + timing.privateCandidateHoldDuration, execute: workItem)
    }

    private func releaseHeldCandidates() {
        heldCandidatesWorkItem?.cancel()
        heldCandidatesWorkItem = nil
        candidateStaging?.holdsPrivateHosts = false
        guard !heldCandidates.isEmpty else { return }
        Current.Log.info("WebRTC adding \(heldCandidates.count) held private candidates for \(cameraEntityId)")
        let candidates = heldCandidates
        heldCandidates.removeAll()
        candidates.forEach(addRemoteCandidate)
    }

    private func handleErrorEvent(_ data: HAData) {
        let code: String? = try? data.decode("code")
        let message: String? = try? data.decode("message")
        Current.Log.error("WebRTC signaling error (\(code ?? "unknown")): \(message ?? "no message")")
        // A camera that passes core's `require_webrtc_support` check but has no WebRTC provider
        // behind it reports "Camera does not support WebRTC" here, as a signaling event rather
        // than a rejected request, so this path needs the same check the request path makes.
        if let message, Self.isWebRTCUnsupported(message: message) {
            isWebRTCUnsupported = true
        }
        handleFailure(reason: message ?? code)
    }

    private func sendCandidate(_ candidate: RTCIceCandidate) {
        guard let sessionId else {
            // No session yet, store for later
            pendingCandidates.append(candidate)
            return
        }
        guard let api = Current.api(for: server) else {
            assertionFailure("API for server is nil")
            return
        }
        // Send candidate to backend
        api.connection.send(.init(type: .webSocket(Constants.candidate.rawValue), data: [
            "entity_id": cameraEntityId,
            "session_id": sessionId,
            "candidate": WebRTCSignalingCandidate.payload(for: candidate),
        ])) { result in
            switch result {
            case let .success(data):
                Current.Log.verbose("Sent candidate: \(data)")
            case let .failure(error):
                Current.Log.error("Failed to send candidate: \(error.localizedDescription)")
            }
        }
    }
}

extension WebRTCViewPlayerViewModel: WebRTCClientDelegate {
    func webRTCClient(_ client: WebRTCStreamClient, didDiscoverLocalCandidate candidate: RTCIceCandidate) {
        // WebRTC delegate callbacks arrive on its signaling thread; all view model state is
        // main-thread confined.
        DispatchQueue.main.async { [weak self] in
            self?.sendCandidate(candidate)
        }
    }

    func webRTCClient(_ client: WebRTCStreamClient, didChangeConnectionState state: RTCIceConnectionState) {
        Current.Log.info("WebRTC connection state changed to: \(state)")
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            // Ignore state changes from a connection that was already torn down/replaced.
            guard client === webRTCClient else { return }
            switch state {
            case .connected, .completed:
                // Back on its feet, and the attempts it took to get here shouldn't count against a
                // later interruption in what may be a long watch.
                cancelDisconnectRecovery()
                connectionRetries = 0
                releaseHeldCandidates()
            case .failed:
                handleConnectionFailure()
            case .disconnected:
                // Not fatal on its own: WebRTC re-checks and often recovers. Moving between
                // networks lands here too and never recovers, which is what the grace period sorts
                // out one way or the other.
                scheduleDisconnectRecovery()
            default:
                break
            }
        }
    }

    func webRTCClient(_ client: WebRTCStreamClient, didReceiveData data: Data) {
        Current.Log.info("WebRTC client received data of size: \(data.count) bytes")
    }
}
