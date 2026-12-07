import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import XCTest

/// What the WebRTC player passes between its view model and the screen around it: whether another
/// player is standing in for it, when its picture starts, and when it gives up.
@MainActor
final class WebRTCVideoPlayerViewTests: XCTestCase {
    private final class Screen: ObservableObject {
        @Published var hasStandIn = false
        @Published var showLoader = true
        var fallbacks = 0
        var started = 0
    }

    private struct Player: View {
        @ObservedObject var screen: Screen
        let server: Server
        let viewModel: WebRTCViewPlayerViewModel

        var body: some View {
            WebRTCVideoPlayerView(
                server: server,
                cameraEntityId: "camera.front_door",
                hasStandIn: screen.hasStandIn,
                controlsVisible: .constant(true),
                showLoader: $screen.showLoader,
                viewModel: viewModel,
                onWebRTCUnsupported: { screen.fallbacks += 1 },
                onVideoStarted: { screen.started += 1 }
            )
        }
    }

    private var previousServers: ServerManager!
    private var server: Server!
    private var connection: HAMockConnection!
    private var viewModel: WebRTCViewPlayerViewModel!
    private var screen: Screen!
    private var window: UIWindow?
    private var previousRoot: UIViewController?

    private let unsupportedMessage =
        "Camera does not support WebRTC, frontend_stream_types={<StreamType.HLS: 'hls'>}"

    override func setUp() {
        super.setUp()
        previousServers = Current.servers
        let servers = FakeServerManager()
        Current.servers = servers
        server = servers.addFake()
        let api = HomeAssistantAPI(server: server)
        connection = HAMockConnection()
        connection.setState(.ready(version: "1.0-mock"), waitForQueue: false)
        api.connection = connection
        Current.cachedApis[server.identifier] = api
        screen = Screen()
        viewModel = makeViewModel(connectionTimeout: 60)
    }

    override func tearDown() {
        window?.rootViewController = previousRoot
        window = nil
        previousRoot = nil
        // A request or subscription the test never answers holds the code under test, and through it
        // the API: XCTest keeps this test case alive for the whole run, and an API left alive stays
        // registered with the app sensor container, which every later sensor signal fans out to.
        connection?.pendingRequests.removeAll()
        connection?.pendingSubscriptions.removeAll()
        viewModel.stop()
        viewModel = nil
        screen = nil
        Current.cachedApis = [:]
        Current.servers = previousServers
        connection = nil
        server = nil
        super.tearDown()
    }

    func testAPlayerWithAStandInTellsItsViewModelWhenItAppears() throws {
        screen.hasStandIn = true

        try showPlayer()

        spinMain { viewModel.hasStandIn }
    }

    func testAStandInThatShowsUpLaterReachesTheViewModel() throws {
        try showPlayer()
        _ = try waitForRequest("camera/webrtc/get_client_config")
        XCTAssertFalse(viewModel.hasStandIn)

        screen.hasStandIn = true
        spinMain { viewModel.hasStandIn }

        screen.hasStandIn = false
        spinMain { !viewModel.hasStandIn }
    }

    func testAnUnsupportedCameraHandsOverToTheNextPlayerOnce() throws {
        try showPlayer()
        try waitForRequest("camera/webrtc/get_client_config").completion(.success(.init(value: [
            "configuration": ["iceServers": [["urls": ["stun:stun.example.com:3478"]]]],
        ])))
        spinMain { !connection.pendingSubscriptions.isEmpty }
        let offer = try XCTUnwrap(connection.pendingSubscriptions.first)

        offer.initiated(.failure(.external(.init(code: "webrtc_offer_failed", message: unsupportedMessage))))

        spinMain { screen.fallbacks > 0 && !screen.showLoader }
        XCTAssertEqual(screen.fallbacks, 1)
    }

    func testAStreamThatTimesOutHandsOverToTheNextPlayer() throws {
        viewModel = makeViewModel(connectionTimeout: 0.2)

        try showPlayer()

        spinMain { screen.fallbacks > 0 && !screen.showLoader }
        XCTAssertEqual(screen.fallbacks, 1)
        XCTAssertFalse(viewModel.isWebRTCUnsupported)
    }

    func testTheFirstFrameIsReportedToTheScreen() throws {
        let controller = try showPlayer()
        spinMain { playerController(in: controller.view) != nil }
        let player = try XCTUnwrap(playerController(in: controller.view))

        player.onVideoStarted?()

        spinMain { screen.started > 0 }
        XCTAssertEqual(screen.started, 1)
        XCTAssertEqual(screen.fallbacks, 0)
    }

    // MARK: - Helpers

    private func makeViewModel(connectionTimeout: TimeInterval) -> WebRTCViewPlayerViewModel {
        WebRTCViewPlayerViewModel(
            server: server,
            cameraEntityId: "camera.front_door",
            makeClient: { WebRTCFakeStreamClient(configuration: $0) },
            timing: .init(
                connectionTimeout: connectionTimeout,
                disconnectedGracePeriod: 60,
                signalingStallTimeout: 60,
                connectionWaitTimeout: 60,
                backgroundTeardownDelay: 60
            )
        )
    }

    @discardableResult
    private func showPlayer() throws -> UIViewController {
        let window = try XCTUnwrap(
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.windows.first }.first
        )
        let controller = UIHostingController(rootView: Player(screen: screen, server: server, viewModel: viewModel))
        previousRoot = window.rootViewController
        self.window = window
        window.rootViewController = controller
        window.makeKeyAndVisible()
        return controller
    }

    private func playerController(in view: UIView) -> WebRTCVideoPlayerViewController? {
        if let player = view.next as? WebRTCVideoPlayerViewController {
            return player
        }
        return view.subviews.lazy.compactMap { self.playerController(in: $0) }.first
    }

    private func waitForRequest(_ command: String) throws -> HAMockConnection.PendingRequest {
        spinMain { connection.pendingRequests.contains { $0.request.type.command == command } }
        return try XCTUnwrap(connection.pendingRequests.first { $0.request.type.command == command })
    }

    private func spinMain(
        timeout: TimeInterval = 30,
        file: StaticString = #filePath,
        line: UInt = #line,
        until condition: () -> Bool
    ) {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
        }
        XCTAssertTrue(condition(), "Timed out spinning the main run loop", file: file, line: line)
    }
}
