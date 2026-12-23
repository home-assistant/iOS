import AVFoundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
import MediaPlayer
@testable import Shared
import SharedTesting
import Testing
import UIKit

@Suite(.sharedState)
@MainActor
struct CarPlayCameraPlayerTests {
    private final class AudioSessionSpy {
        private let lock = NSLock()
        private var _activations = 0
        private var _deactivations = 0
        var activations: Int { lock.withLock { _activations } }
        var deactivations: Int { lock.withLock { _deactivations } }
        /// Whether both calls fail, as they do when the system refuses the session.
        var isRefused = false

        lazy var session = CarPlayCameraAudioSession(
            activate: { [self] in
                lock.withLock { _activations += 1 }
                if isRefused { throw AVError(.sessionNotRunning) }
            },
            deactivate: { [self] in
                lock.withLock { _deactivations += 1 }
                if isRefused { throw AVError(.sessionNotRunning) }
            }
        )
    }

    private let server: Server
    private let connection = HAMockConnection()
    private let audioSession = AudioSessionSpy()
    private let bridge = FakeCameraLiveBridge()
    private let camera: CarPlayCamera
    private let sut: CarPlayCameraPlayer

    init() {
        let servers = FakeServerManager()
        Current.servers = servers
        let local = Server.fake { info in
            // Reserved for documentation: nothing answers there, not even to refuse.
            info.connection.set(address: URL(string: "http://192.0.2.1:9"), for: .external)
        }
        self.server = servers.add(identifier: local.identifier, serverInfo: local.info)
        let api = HomeAssistantAPI(server: server)
        connection.setState(.ready(version: "1.0-mock"), waitForQueue: false)
        api.connection = connection
        Current.cachedApis = [server.identifier: api]
        self.camera = CarPlayCamera(
            serverId: server.identifier.rawValue,
            entityId: "camera.door",
            name: "Door",
            isAvailable: true
        )
        self.sut = CarPlayCameraPlayer(audioSession: audioSession.session, makeBridge: { [bridge] _, _ in bridge })
    }

    private func finish() {
        sut.stop()
        connection.pendingRequests.removeAll()
    }

    private func answerStreamRequest(with result: Result<HAData, HAError>) async throws {
        let hasAsked = await carPlayEventually { !connection.pendingRequests.isEmpty }
        try #require(hasAsked)
        let request = connection.pendingRequests.removeFirst()
        #expect(request.request.type == .webSocket("camera/stream"))
        #expect(request.request.data["entity_id"] as? String == "camera.door")
        request.completion(result)
    }

    private var playedURL: URL? {
        (sut.player?.currentItem?.asset as? AVURLAsset)?.url
    }

    @Test func theCameraIsPlayedFromThePhoneOnTheCarsDisplay() async throws {
        defer { finish() }
        try await sut.play(camera, artwork: UIImage(systemSymbol: .video))

        let player = try #require(sut.player)
        #expect(sut.isActive)
        #expect(playedURL?.lastPathComponent == "live.m3u8")
        #expect(player.allowsExternalPlayback)
        #expect(!player.isMuted, "there is no sound to begin with")
        #expect(player.currentItem?.nowPlayingInfo?[MPMediaItemPropertyTitle] as? String == "Door")
        let artwork = try #require(
            player.currentItem?.nowPlayingInfo?[MPMediaItemPropertyArtwork] as? MPMediaItemArtwork
        )
        #expect(artwork.image(at: CGSize(width: 10, height: 10)) != nil)
        #expect(audioSession.activations == 1)
        #expect(audioSession.deactivations == 0)
    }

    /// CarPlay only opens its video player when it sees playback start, so a second camera needs a
    /// player of its own.
    @Test func anotherCameraGetsANewPlayer() async throws {
        defer { finish() }
        try await sut.play(camera, artwork: nil)
        let first = try #require(sut.player)

        try await sut.play(camera, artwork: nil)

        #expect(sut.player !== first)
        #expect(first.currentItem == nil)
        #expect(bridge.stopCount == 1)
    }

    @Test func aCameraWithoutWebRTCPlaysTheServersStream() async throws {
        defer { finish() }
        bridge.result = .failure(CarPlayCameraLiveBridge.BridgeError.webRTCFailed)
        bridge.whileStarting = { [bridge] in
            await MainActor.run { bridge.onFailure?(CarPlayCameraLiveBridge.BridgeError.webRTCFailed) }
        }
        async let playing: Void = sut.play(camera, artwork: nil)
        try await answerStreamRequest(with: .success(.dictionary(["url": "/api/hls/token/master_playlist.m3u8"])))
        try await playing

        #expect(playedURL?.absoluteString == "http://192.0.2.1:9/api/hls/token/master_playlist.m3u8")
        #expect(sut.player?.isMuted == true, "the camera's microphone doesn't belong on the car's speakers")
    }

    @Test func aCameraWithoutAnyStreamSaysSo() async throws {
        defer { finish() }
        bridge.result = .failure(CarPlayCameraLiveBridge.BridgeError.webRTCFailed)
        bridge.whileStarting = { [bridge] in await MainActor.run { bridge.onFailure?(URLError(.unknown)) } }
        let playing = Task { try await sut.play(camera, artwork: nil) }
        try await answerStreamRequest(with: .failure(.external(.init(code: "start_stream_failed", message: "no"))))

        let result = await playing.result
        guard case let .failure(error) = result, case .noStream? = error as? CarPlayOperationError else {
            Issue.record("Expected no stream, got \(result)")
            return
        }
        #expect(!sut.isActive)
        #expect(audioSession.deactivations == 1, "music that was playing has to come back")
    }

    /// The player is already open by the time the camera turns out not to send anything.
    @Test func thePlayerMovesOnToTheServersStream() async throws {
        defer { finish() }
        try await sut.play(camera, artwork: nil)
        let player = try #require(sut.player)
        bridge.onFailure?(CarPlayCameraLiveBridge.BridgeError.timedOut)
        try await answerStreamRequest(with: .success(.dictionary(["url": "/api/hls/token/master_playlist.m3u8"])))

        let hasMovedOn = await carPlayEventually { playedURL?.lastPathComponent == "master_playlist.m3u8" }
        #expect(hasMovedOn)
        #expect(sut.player === player)
        #expect(player.isMuted)
        #expect(bridge.stopCount == 1)
    }

    /// Nothing listens on the bridge's address here, like a display that can't reach the phone. Nothing
    /// answers for the server's stream either, which leaves nothing to play.
    @Test func whenNothingLoadsTheDriverIsTold() async throws {
        defer { finish() }
        let refusing = try #require(URL(string: "http://127.0.0.1:9"))
        bridge.result = .success(refusing.appendingPathComponent("live.m3u8"))
        server.update { $0.connection.set(address: refusing, for: .external) }
        var errors: [CarPlayOperationError] = []
        sut.onFailure = { errors.append($0) }
        try await sut.play(camera, artwork: nil)
        try await answerStreamRequest(with: .success(.dictionary(["url": "/api/hls/token/master_playlist.m3u8"])))

        let isTold = await LoadTolerantDeadline.waitUntil { !errors.isEmpty }
        #expect(isTold)
        #expect(errors.count == 1)
        #expect(!sut.isActive)
    }

    @Test(arguments: [
        Result<HAData, HAError>.failure(.internal(debugDescription: "test")),
        .success(.dictionary([:])),
    ])
    func whenTheServersStreamIsNoOptionTheDriverIsTold(answer: Result<HAData, HAError>) async throws {
        defer { finish() }
        var errors: [CarPlayOperationError] = []
        sut.onFailure = { errors.append($0) }
        try await sut.play(camera, artwork: nil)
        bridge.onFailure?(URLError(.unknown))
        try await answerStreamRequest(with: answer)

        let isTold = await carPlayEventually { !errors.isEmpty }
        #expect(isTold)
        #expect(!sut.isActive)
    }

    @Test func aServerWithoutAnAddressHasNoStream() async throws {
        defer { finish() }
        var errors: [CarPlayOperationError] = []
        sut.onFailure = { errors.append($0) }
        try await sut.play(camera, artwork: nil)
        server.update { $0.connection.set(address: nil, for: .external) }
        bridge.onFailure?(URLError(.unknown))
        try await answerStreamRequest(with: .success(.dictionary(["url": "/api/hls/token/master_playlist.m3u8"])))

        let isTold = await carPlayEventually { !errors.isEmpty }
        #expect(isTold)
    }

    @Test func theCarsControlsReachThePlayer() async throws {
        defer { finish() }
        #expect(sut.handle(.play) == .noActionableNowPlayingItem)
        try await sut.play(camera, artwork: nil)
        let player = try #require(sut.player)

        #expect(sut.handle(.pause) == .success)
        #expect(player.rate == 0)
        #expect(sut.handle(.togglePlayPause) == .success)
        #expect(player.rate == 1)
        #expect(sut.handle(.play) == .success)
        #expect(player.rate == 1)
        #expect(sut.handle(.stop) == .success)
        #expect(!sut.isActive)
    }

    /// The player takes the session itself when it starts, so being refused it isn't the end.
    @Test func aRefusedAudioSessionDoesNotStopPlayback() async throws {
        defer { finish() }
        audioSession.isRefused = true
        try await sut.play(camera, artwork: nil)

        #expect(sut.isActive)
        sut.stop()
        #expect(audioSession.deactivations == 1)
    }

    /// Music that was playing has to come back when the driver leaves before the camera starts.
    @Test func leavingWhileTheCameraStartsReleasesTheAudioSession() async throws {
        let activating = AsyncStream<Void>.makeStream()
        let hasLeft = DispatchSemaphore(value: 0)
        let session = CarPlayCameraAudioSession(
            activate: {
                activating.continuation.yield()
                hasLeft.wait()
            },
            deactivate: audioSession.session.deactivate
        )
        let sut = CarPlayCameraPlayer(audioSession: session, makeBridge: { [bridge] _, _ in bridge })
        let playing = Task { try await sut.play(camera, artwork: nil) }
        for await _ in activating.stream {
            break
        }
        playing.cancel()
        sut.stop()
        #expect(audioSession.deactivations == 0, "there is nothing to release yet")
        hasLeft.signal()

        let result = await playing.result
        #expect(throws: CancellationError.self) { try result.get() }
        #expect(!sut.isActive)
        #expect(audioSession.deactivations == 1)
    }

    /// The first camera's session arrives late, when the second one already needs it.
    @Test func aReplacedCameraLeavesTheAudioSessionAlone() async throws {
        let activating = AsyncStream<Void>.makeStream()
        let isReplaced = DispatchSemaphore(value: 0)
        let isFirst = HAProtected<Bool>(value: true)
        let session = CarPlayCameraAudioSession(
            activate: {
                let waits = isFirst.mutate { value -> Bool in
                    defer { value = false }
                    return value
                }
                guard waits else { return }
                activating.continuation.yield()
                isReplaced.wait()
            },
            deactivate: audioSession.session.deactivate
        )
        let sut = CarPlayCameraPlayer(audioSession: session, makeBridge: { [bridge] _, _ in bridge })
        let replaced = Task { try await sut.play(camera, artwork: nil) }
        for await _ in activating.stream {
            break
        }

        try await sut.play(camera, artwork: nil)
        isReplaced.signal()

        let result = await replaced.result
        #expect(throws: CancellationError.self) { try result.get() }
        #expect(sut.isActive)
        #expect(audioSession.deactivations == 0)
        sut.stop()
        #expect(audioSession.deactivations == 1)
    }

    @Test func aCameraOfAnUnknownOrUnreachableServerIsRefused() async throws {
        defer { finish() }
        let unknown = CarPlayCamera(serverId: "gone", entityId: "camera.door", name: "Door", isAvailable: true)
        await #expect(throws: CarPlayOperationError.self) { try await sut.play(unknown, artwork: nil) }

        server.update { $0.connection.set(address: nil, for: .external) }
        Current.cachedApis = [:]
        await #expect(throws: CarPlayOperationError.self) { try await sut.play(camera, artwork: nil) }
        #expect(!sut.isActive)
    }

    /// Without a bridge of its own, the player asks the server for the camera over WebRTC.
    @Test func theAppsPlayerStartsWithWebRTC() async {
        defer { finish() }
        let sut = CarPlayCameraPlayer(audioSession: audioSession.session)
        let playing = Task { try await sut.play(camera, artwork: nil) }

        let hasAsked = await carPlayEventually {
            connection.pendingRequests.contains { $0.request.type == .webSocket("camera/webrtc/get_client_config") }
        }
        #expect(hasAsked)
        playing.cancel()
        _ = await playing.result
        sut.stop()
    }

    /// What the app itself uses, which the simulator may refuse.
    @Test func theAppsAudioSessionIsForVideoOnAnotherDisplay() {
        let previous = AVAudioSession.sharedInstance().category
        defer { try? AVAudioSession.sharedInstance().setCategory(previous) }
        try? CarPlayCameraAudioSession.system.activate()
        #expect(AVAudioSession.sharedInstance().routeSharingPolicy == .longFormVideo)
        try? CarPlayCameraAudioSession.system.deactivate()
    }
}
