@testable import HomeAssistant
@testable import Shared
import SharedTesting
import WebKit
import XCTest

@MainActor
final class DashboardPreviewCaptureTests: XCTestCase {
    private let id = UUID().uuidString
    private let address = "https://example.invalid/lovelace/home"
    private let portrait = CGSize(width: 390, height: 844)
    private let landscape = CGSize(width: 844, height: 390)
    private var settings: PrivateSettingsStore!
    private var previousCachedApis: [Identifier<Server>: HomeAssistantAPI]!

    override func setUp() {
        super.setUp()
        settings = PrivateSettingsStore()
        previousCachedApis = Current.cachedApis
        Current.settingsStore.dashboardPreviewEnabled = true
    }

    override func tearDown() {
        DashboardPreviewStore.clear(serverID: id)
        Current.cachedApis = previousCachedApis
        previousCachedApis = nil
        settings.restore()
        settings = nil
        super.tearDown()
    }

    private func controller(for url: URL, networks: [String]? = nil) -> WebViewController {
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: url, for: .external)
            $0.connection.internalSSIDs = networks
            $0.connection.internalHardwareAddresses = nil
        }
        let controller = WebViewController(server: server)
        controller.webView = WKWebView(frame: CGRect(origin: .zero, size: portrait))
        return controller
    }

    func testHTTPPreviewRequiresTheConfiguredHomeNetworkAndInternalAddress() throws {
        let cached = Current.connectivity.lastKnownNetworkState
        let network = Current.connectivity.simpleNetworkType
        defer {
            Current.connectivity.lastKnownNetworkState = cached
            Current.connectivity.simpleNetworkType = network
        }
        Current.connectivity.simpleNetworkType = { .wifi }
        let local = try XCTUnwrap(URL(string: "http://homeassistant.local:8123/lovelace/home"))
        let external = try XCTUnwrap(URL(string: address))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: local, for: .internal)
            $0.connection.set(address: external, for: .external)
            $0.connection.internalSSIDs = ["Home"]
        }
        let controller = WebViewController(server: server)
        controller.webView = WKWebView(frame: CGRect(origin: .zero, size: portrait))
        Current.connectivity.lastKnownNetworkState = { .init(ssid: "Home") }
        XCTAssertNotNil(controller.dashboardStore(for: local))
        let otherPort = try XCTUnwrap(URL(string: "http://homeassistant.local:8124/lovelace/home"))
        XCTAssertNil(controller.dashboardStore(for: otherPort))
        Current.connectivity.simpleNetworkType = { .cellular }
        XCTAssertNil(controller.dashboardStore(for: local))
        Current.connectivity.simpleNetworkType = { .wifi }
        Current.connectivity.lastKnownNetworkState = { .init(ssid: "Away") }
        XCTAssertNil(controller.dashboardStore(for: local))
    }

    func testConfiguredLocalHTTPOnWiFiNeedsNoSSIDEntitlement() throws {
        let network = Current.connectivity.simpleNetworkType
        let cached = Current.connectivity.lastKnownNetworkState
        defer {
            Current.connectivity.simpleNetworkType = network
            Current.connectivity.lastKnownNetworkState = cached
        }
        let url = try XCTUnwrap(URL(string: "http://homeassistant.local:8123/lovelace/home"))
        let local = controller(for: url)
        Current.connectivity.lastKnownNetworkState = { .init() }
        Current.connectivity.simpleNetworkType = { .wifi }
        XCTAssertNotNil(local.dashboardStore(for: url))
        let alternate = try XCTUnwrap(URL(string: "http://192.168.1.42:8123/lovelace/home"))
        XCTAssertNil(local.dashboardStore(for: alternate))
        XCTAssertNotNil(controller(for: alternate).dashboardStore(for: alternate))
        let remote = try XCTUnwrap(URL(string: "http://example.invalid/lovelace/home"))
        XCTAssertNil(controller(for: remote).dashboardStore(for: remote))
        XCTAssertNil(controller(for: url, networks: ["Home"]).dashboardStore(for: url))
        Current.connectivity.simpleNetworkType = { .cellular }
        XCTAssertNil(local.dashboardStore(for: url))
    }

    func testClearInAnotherWindowCancelsCapturesThatHaveNotStarted() async throws {
        let url = try XCTUnwrap(URL(string: address))
        let controller = controller(for: url)
        let model = HomeAssistantViewModel(server: controller.server)
        model.webViewController = controller
        defer { withExtendedLifetime(model) {} }
        controller.connectionState = .loaded
        let pending = try XCTUnwrap(controller.dashboardCaptureTask)
        DashboardPreviewStore.clear(serverID: id)
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
        XCTAssertTrue(pending.isCancelled)
        XCTAssertNil(controller.dashboardCaptureTask)
    }

    func testResizingALoadedDashboardReplacesOnlyThePendingCapture() throws {
        let url = try XCTUnwrap(URL(string: address))
        let controller = controller(for: url)
        defer { controller.dashboardCaptureTask?.cancel() }
        controller.updateDashboardViewport()
        controller.connectionState = .loaded
        let first = try XCTUnwrap(controller.dashboardCaptureTask)
        controller.updateDashboardViewport()
        XCTAssertFalse(first.isCancelled)
        controller.webView.frame.size = landscape
        controller.updateDashboardViewport()
        let replacement = try XCTUnwrap(controller.dashboardCaptureTask)
        XCTAssertTrue(first.isCancelled)
        XCTAssertFalse(replacement.isCancelled)
        controller.handleSceneDidEnterBackground()
        XCTAssertTrue(replacement.isCancelled)
        XCTAssertNil(controller.dashboardCaptureTask)
    }

    private func save(_ size: CGSize, in controller: WebViewController, for url: URL) throws {
        controller.webView.frame.size = size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        let store = try XCTUnwrap(controller.dashboardStore(for: url))
        try store.save(XCTUnwrap(image.jpegData(compressionQuality: 0.9)))
    }

    func testRotationPreservesBothPicturesAndCancelsInFlightReads() async throws {
        let url = try XCTUnwrap(URL(string: address))
        let controller = controller(for: url)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        try save(portrait, in: controller, for: url)
        controller.restoreDashboardPreview(for: url)
        await state.dashboardRead?.value
        XCTAssertEqual(state.dashboardPreview?.windowSize, portrait)

        controller.webView.frame.size = landscape
        controller.updateDashboardViewport()
        await state.dashboardRead?.value
        XCTAssertNil(state.dashboardPreview)
        try save(landscape, in: controller, for: url)
        controller.restoreDashboardPreview(for: url)
        await state.dashboardRead?.value
        XCTAssertEqual(state.dashboardPreview?.windowSize, landscape)

        for size in [portrait, landscape, portrait] {
            controller.webView.frame.size = size
            controller.updateDashboardViewport()
            await state.dashboardRead?.value
            XCTAssertEqual(state.dashboardPreview?.windowSize, size)
        }
        controller.webView.frame.size = landscape
        controller.updateDashboardViewport()
        let pending = try XCTUnwrap(state.dashboardRead)
        controller.webView.frame.size = portrait
        controller.updateDashboardViewport()
        await state.dashboardRead?.value
        XCTAssertTrue(pending.isCancelled)
        XCTAssertEqual(state.dashboardPreview?.windowSize, portrait)
    }

    func testOpeningRootKeepsOnlyTheResolvedDashboardThroughARedirect() async throws {
        let url = try XCTUnwrap(URL(string: address))
        let root = try XCTUnwrap(URL(string: "https://example.invalid/?external_auth=1"))
        let controller = controller(for: url)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        try save(portrait, in: controller, for: url)
        controller.restoreDashboardPreview(for: root)
        await state.dashboardRead?.value
        let image = try XCTUnwrap(state.dashboardPreview?.image)
        controller.dashboardURLDidChange(to: url)
        XCTAssertTrue(state.dashboardPreview?.image === image)
        XCTAssertEqual(state.dashboardRequestURL, url)
        controller.dashboardURLDidChange(to: URL(string: "https://example.invalid/config"))
        XCTAssertNil(state.dashboardPreview)

        controller.restoreDashboardPreview(for: root)
        controller.dashboardURLDidChange(to: url)
        await state.dashboardRead?.value
        XCTAssertNotNil(state.dashboardPreview)
        controller.dashboardURLDidChange(to: URL(string: "https://other.invalid/lovelace/home"))
        XCTAssertNil(state.dashboardPreview)
        XCTAssertNil(state.dashboardRequestURL)
    }

    func testLayoutCanFinishAfterTheRequestButCannotStartAReadInTheBackground() async throws {
        let url = try XCTUnwrap(URL(string: address))
        let controller = controller(for: url)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        try save(portrait, in: controller, for: url)
        controller.webView.frame.size = .zero
        controller.restoreDashboardPreview(for: url)
        XCTAssertNil(state.dashboardRead)
        controller.webView.frame.size = portrait
        controller.updateDashboardViewport()
        await state.dashboardRead?.value
        XCTAssertNotNil(state.dashboardPreview)
        controller.handleSceneDidEnterBackground()
        XCTAssertNil(state.dashboardPreview)
        controller.restoreDashboardPreview(for: url)
        XCTAssertNil(state.dashboardRead)
        XCTAssertNil(state.dashboardRequestURL)
    }

    func testRedirectOrCertificateFailureHidesThePreviousRoute() async throws {
        let url = try XCTUnwrap(URL(string: address))
        let controller = controller(for: url)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        try save(portrait, in: controller, for: url)
        controller.restoreDashboardPreview(for: url)
        await state.dashboardRead?.value
        controller.dashboardURLDidChange(to: url)
        XCTAssertNotNil(state.dashboardPreview)
        controller.dashboardURLDidChange(to: url.deletingLastPathComponent())
        XCTAssertNil(state.dashboardPreview)
        controller.restoreDashboardPreview(for: url)
        await state.dashboardRead?.value
        XCTAssertNotNil(state.dashboardPreview)
        controller.clientCertificateIssue = .required
        XCTAssertNil(state.dashboardPreview)
        XCTAssertNil(controller.dashboardStore(for: url))
    }

    func testAuthenticationFailureAndOptOutStopPendingReads() async throws {
        let url = try XCTUnwrap(URL(string: address))
        let controller = controller(for: url)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        try save(portrait, in: controller, for: url)
        controller.restoreDashboardPreview(for: url)
        let pending = try XCTUnwrap(state.dashboardRead)
        controller.connectionState = .authInvalid
        await pending.value
        XCTAssertTrue(pending.isCancelled)
        XCTAssertNil(state.dashboardPreview)
        controller.connectionState = .unknown
        controller.restoreDashboardPreview(for: url)
        await state.dashboardRead?.value
        XCTAssertNil(state.dashboardPreview)
        try save(portrait, in: controller, for: url)
        controller.restoreDashboardPreview(for: url)
        Current.settingsStore.dashboardPreviewEnabled = false
        await state.dashboardRead?.value
        XCTAssertNil(state.dashboardPreview)
        controller.restoreDashboardPreview(for: url)
        XCTAssertNil(state.dashboardRead)
        XCTAssertNil(state.dashboardRequestURL)
    }
}
