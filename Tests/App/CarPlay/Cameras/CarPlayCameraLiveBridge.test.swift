import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The camera's WebRTC frames in, an address `AVPlayer` can open out.
@Suite(.sharedState)
@MainActor
struct CarPlayCameraLiveBridgeTests {
    private let server: Server
    private let connection = HAMockConnection()
    private let frames = CameraFrames()
    private let segmenter: CarPlayCameraSegmenter

    init() {
        let servers = FakeServerManager()
        Current.servers = servers
        self.server = servers.addFake()
        let api = HomeAssistantAPI(server: server)
        connection.setState(.ready(version: "1.0-mock"), waitForQueue: false)
        api.connection = connection
        Current.cachedApis = [server.identifier: api]
        self.segmenter = CarPlayCameraSegmenter(currentTime: { [frames] in frames.currentTime })
    }

    private func makeBridge(videoTimeout: TimeInterval = 60) -> CarPlayCameraLiveBridge {
        CarPlayCameraLiveBridge(
            haServer: server,
            cameraEntityId: "camera.door",
            segmenter: segmenter,
            server: CarPlayCameraHLSServer(findAddresses: { ["en0": "127.0.0.1"] }),
            videoTimeout: videoTimeout,
            makeClient: { WebRTCFakeStreamClient(configuration: $0) }
        )
    }

    private func finish(_ bridge: CarPlayCameraLiveBridge) {
        bridge.stop()
        connection.pendingRequests.removeAll()
        connection.pendingSubscriptions.removeAll()
    }

    @Test func theCamerasFramesAreServedAtTheAddress() async throws {
        let bridge = makeBridge()
        defer { finish(bridge) }
        let url = try await bridge.start()
        var playlist: String?
        let loading = Task { @MainActor in
            playlist = try await String(decoding: URLSession.shared.data(from: url).0, as: UTF8.self)
        }

        let frame = try CameraFrames.decodedInHardware()
        let isServed = await frames.send(frame, to: segmenter) { playlist != nil }
        loading.cancel()

        #expect(isServed)
        #expect(playlist?.contains("0.m4s") == true)
    }

    @Test func aCameraThatSendsNothingIsReported() async throws {
        let bridge = makeBridge(videoTimeout: 0.05)
        defer { finish(bridge) }
        var errors: [Error] = []
        bridge.onFailure = { errors.append($0) }

        _ = try await bridge.start()

        let isReported = await carPlayEventually { !errors.isEmpty }
        #expect(isReported)
        #expect(errors.first as? CarPlayCameraLiveBridge.BridgeError == .timedOut)
    }

    /// WebRTC can stay connected to a camera that stopped sending.
    @Test func aCameraThatStopsSendingIsReported() async throws {
        let bridge = makeBridge(videoTimeout: 1)
        defer { finish(bridge) }
        var errors: [Error] = []
        bridge.onFailure = { errors.append($0) }
        _ = try await bridge.start()
        var sent = 0
        _ = try await frames.send(CameraFrames.decodedInHardware(), to: segmenter) {
            sent += 1
            return sent > 300
        }
        #expect(errors.isEmpty)

        let isReported = await LoadTolerantDeadline.waitUntil { !errors.isEmpty }
        #expect(isReported)
        #expect(errors.first as? CarPlayCameraLiveBridge.BridgeError == .timedOut)
    }

    @Test func aCameraWithoutWebRTCIsReported() async throws {
        let bridge = makeBridge()
        defer { finish(bridge) }
        var errors: [Error] = []
        bridge.onFailure = { errors.append($0) }
        _ = try? await bridge.start()

        let hasAsked = await carPlayEventually { !connection.pendingRequests.isEmpty }
        try #require(hasAsked)
        connection.pendingRequests.removeFirst().completion(
            .failure(.external(.init(code: "webrtc", message: "Camera does not support WebRTC")))
        )

        let isReported = await carPlayEventually { !errors.isEmpty }
        #expect(isReported)
        #expect(errors.first as? CarPlayCameraLiveBridge.BridgeError == .webRTCFailed)
    }

    @Test func framesThatCannotBeEncodedAreReported() async throws {
        let bridge = makeBridge()
        defer { finish(bridge) }
        var errors: [Error] = []
        bridge.onFailure = { errors.append($0) }
        _ = try await bridge.start()

        let frame = try CameraFrames.unusable()
        let isReported = await frames.send(frame, to: segmenter) { !errors.isEmpty }

        #expect(isReported)
    }

    @Test func aPhoneWithoutAnAddressCannotServe() async {
        let bridge = CarPlayCameraLiveBridge(
            haServer: server,
            cameraEntityId: "camera.door",
            server: CarPlayCameraHLSServer(findAddresses: { [:] }),
            makeClient: { WebRTCFakeStreamClient(configuration: $0) }
        )
        defer { finish(bridge) }

        await #expect(throws: URLError.self) { _ = try await bridge.start() }
    }

    /// The bridge the app itself uses: a real peer connection that only asks for video.
    @Test func theAppsBridgeStartsAndStops() async throws {
        let bridge = CarPlayCameraLiveBridge(haServer: server, cameraEntityId: "camera.door")
        defer { finish(bridge) }
        let address = try? await bridge.start()
        let hasAsked = await carPlayEventually { !connection.pendingRequests.isEmpty }
        try #require(hasAsked)
        connection.pendingRequests.removeFirst().completion(.success(.dictionary([:])))

        let hasOffered = await carPlayEventually { !connection.pendingSubscriptions.isEmpty }
        #expect(hasOffered)
        let offer = try #require(connection.pendingSubscriptions.first?.request.data["offer"] as? String)
        #expect(offer.contains("m=video"))
        #expect(!offer.contains("m=audio"), "playing audio would take the video off the car's display")
        #expect(address?.lastPathComponent == "live.m3u8" || address == nil)
    }
}
