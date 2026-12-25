@testable import HomeAssistant
import Improv_iOS
@testable import Shared
import SwiftUI
import WebKit
import XCTest

@MainActor
final class OfflineDashboardTests: XCTestCase {
    private let id = UUID().uuidString
    private let address = "https://example.invalid/lovelace/home"
    private let payload: [String: Any] = [
        "title": "Home", "path": "/lovelace/home",
        "items": [["name": "Kitchen", "value": "22 °C"], ["name": "Hall", "value": "Off"]],
    ]

    private func store(
        _ url: String? = nil,
        login: String = "fixture",
        version: String = "1",
        trusted: URL? = nil
    ) -> OfflineDashboard.Store? {
        guard let url = URL(string: url ?? address) else { return nil }
        return OfflineDashboard.Store(
            serverID: id,
            login: login,
            version: version,
            url: url,
            trustedInternalURL: trusted
        )
    }

    func testRejectsUntrustedHTTPAndDeepLinks() throws {
        let local = "http://homeassistant.local:8123/lovelace/home"
        let trusted = try XCTUnwrap(URL(string: local))
        XCTAssertNil(store(local))
        XCTAssertNil(store("http://homeassistant.local/lovelace/home", trusted: trusted))
        XCTAssertNil(store("http://other.local:8123/lovelace/home", trusted: trusted))
        XCTAssertNotNil(store(local, trusted: trusted))
        XCTAssertNil(store(login: ""))
        for suffix in ["?code=private", "#dialog", "/more", "%2f", "//"] {
            XCTAssertNil(store(address + suffix))
        }
        XCTAssertNil(store("https://user:pass@example.invalid/"))
    }

    func testFailedUpdateRemovesThePreviousPreview() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        source.save(payload, preview: Data([1]))
        let original = await source.read()
        XCTAssertNotNil(original?.preview)

        // JSONEncoder rejects a non-finite timestamp after the payload has passed validation.
        source.save(payload, now: Date(timeIntervalSinceReferenceDate: .infinity))
        let afterFailure = await source.read()
        XCTAssertNil(afterFailure)
    }

    func testResizingALoadedDashboardReplacesOnlyThePendingCapture() throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        let controller = WebViewController(server: .fake())
        defer {
            controller.dashboardCaptureTask?.cancel()
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
        }
        Current.settingsStore.offlineDashboardEnabled = true
        let web = DashboardWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        controller.webView = web
        controller.updateDashboardViewport()
        controller.connectionState = .loaded
        let first = try XCTUnwrap(controller.dashboardCaptureTask)
        controller.updateDashboardViewport()
        XCTAssertFalse(first.isCancelled)

        web.frame.size = CGSize(width: 844, height: 390)
        controller.updateDashboardViewport()
        let replacement = try XCTUnwrap(controller.dashboardCaptureTask)
        XCTAssertTrue(first.isCancelled)
        XCTAssertFalse(replacement.isCancelled)
    }

    func testHTTPPreviewRequiresTheConfiguredHomeNetworkAndInternalAddress() throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        let cached = Current.connectivity.lastKnownNetworkState
        defer {
            Current.connectivity.lastKnownNetworkState = cached
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
        }
        Current.settingsStore.offlineDashboardEnabled = true
        let local = try XCTUnwrap(URL(string: "http://homeassistant.local:8123/lovelace/home"))
        let external = try XCTUnwrap(URL(string: address))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: local, for: .internal)
            $0.connection.set(address: external, for: .external)
            $0.connection.internalSSIDs = ["Home"]
        }
        let controller = WebViewController(server: server)
        Current.connectivity.lastKnownNetworkState = { .init(ssid: "Home") }
        XCTAssertNotNil(controller.offlineStore(for: local))
        let otherPort = try XCTUnwrap(URL(string: "http://homeassistant.local:8124/lovelace/home"))
        XCTAssertNil(controller.offlineStore(for: otherPort))
        Current.connectivity.lastKnownNetworkState = { .init(ssid: "Away") }
        XCTAssertNil(controller.offlineStore(for: local))
    }

    func testSavedImageIsHiddenWhileTheWindowChangesShape() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        source.save(payload)
        let saved = await source.read()
        let entry = try XCTUnwrap(saved)
        let portrait = CGSize(width: 390, height: 844)
        let landscape = CGSize(width: 844, height: 390)
        func render(_ color: UIColor, in size: CGSize) throws -> Data {
            let picture = UIGraphicsImageRenderer(size: portrait).image { context in
                color.setFill()
                context.fill(CGRect(origin: .zero, size: portrait))
            }
            let view = OfflineDashboardView(entry: entry, preview: picture, retry: nil, dismiss: {})
                .frame(width: size.width, height: size.height)
            return try XCTUnwrap(ImageRenderer(content: view).uiImage?.pngData())
        }

        // The dashboard pixels affect the matching view, but never leak into a resized window.
        XCTAssertNotEqual(try render(.red, in: portrait), try render(.blue, in: portrait))
        XCTAssertEqual(try render(.red, in: landscape), try render(.blue, in: landscape))
    }

    func testSummaryFromYesterdayIncludesTheDate() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        let midnight = Calendar.current.startOfDay(for: Date())
        let yesterday = midnight.addingTimeInterval(-60)
        source.save(payload, now: yesterday)
        let saved = await source.read(now: midnight)
        let entry = try XCTUnwrap(saved)
        let driver = await SwiftUIScreenDriver.show(
            OfflineDashboardView(entry: entry, retry: nil, dismiss: {}),
            inNavigationStack: false
        )
        defer { driver.close() }
        let labels = await driver.accessibilityLabels()
        let date = yesterday.formatted(.dateTime.day().month().hour().minute())
        XCTAssertTrue(labels.contains { $0.contains(date) }, "\(labels)")
    }

    func testReadIsScopedToLoginOriginVersionAndViewAndExpires() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        let now = Date()
        source.save(payload, now: now)
        let entry = await source.read(now: now)
        XCTAssertEqual(entry?.dashboard.items.first?.value, "22 °C")
        let root = await store("https://example.invalid/?external_auth=1")?.read(now: now)
        XCTAssertEqual(root, entry)
        let defaultURL = await store("https://example.invalid?external_auth=1")?.read(now: now)
        XCTAssertEqual(defaultURL, entry)
        for other in [
            store(login: "other"),
            store(version: "2"),
            store("https://other.invalid/"),
            store("https://example.invalid/lovelace/other"),
        ] {
            let otherStore = try XCTUnwrap(other)
            let saved = await otherStore.read()
            XCTAssertNil(saved)
        }
        for interval in [-1.0, 86400] {
            let expired = await source.read(now: now.addingTimeInterval(interval))
            XCTAssertNil(expired)
        }
    }

    func testHTTPReadAndClearDuringPendingSave() async throws {
        let local = "http://homeassistant.local:8123/lovelace/home"
        let source = try XCTUnwrap(store(local, trusted: URL(string: local)))
        source.save(payload)
        let read = await source.read()
        XCTAssertEqual(read?.dashboard.title, "Home")
        source.save(payload)
        OfflineDashboard.Store.clear(serverID: id)
        let cleared = await source.read()
        XCTAssertNil(cleared)
    }

    func testAssetCleanupKeepsTheSummaryButBrowserResetRemovesIt() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        let handler = WebsiteDataStoreHandler { _, completion in completion() }
        source.save(payload)
        handler.cleanCache(dataTypes: [WKWebsiteDataTypeDiskCache])
        let afterAssetPurge = await source.read()
        XCTAssertNotNil(afterAssetPurge)
        handler.cleanCache()
        let afterReset = await source.read()
        XCTAssertNil(afterReset)
    }

    func testRejectsMalformedAndMismatchedDataAndDropsEmptyViews() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        for change: [String: Any] in [
            ["path": "/different"], ["items": "invalid"], ["title": ""],
            ["items": Array(repeating: ["name": "A", "value": "B"], count: 49)],
            ["title": String(repeating: "a", count: 161)],
            ["items": [["name": "a", "value": ""]]],
        ] {
            source.save(payload.merging(change) { _, value in value })
            let invalid = await source.read()
            XCTAssertNil(invalid)
        }
        source.save(payload)
        source.save(payload.merging(["items": []]) { _, value in value })
        let removed = await source.read()
        XCTAssertNil(removed)
    }

    func testConfiguredLocalHTTPOnWiFiNeedsNoSSIDEntitlement() throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        let network = Current.connectivity.simpleNetworkType
        let cached = Current.connectivity.lastKnownNetworkState
        defer {
            Current.connectivity.simpleNetworkType = network
            Current.connectivity.lastKnownNetworkState = cached
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
        }
        let url = try XCTUnwrap(URL(string: "http://homeassistant.local:8123/lovelace/home"))
        func controller(for address: URL, networks: [String]? = nil) -> WebViewController {
            let server = Server.fake(identifier: .init(rawValue: id)) {
                $0.connection.set(address: address, for: .external)
                $0.connection.internalSSIDs = networks
                $0.connection.internalHardwareAddresses = nil
            }
            return WebViewController(server: server)
        }
        let local = controller(for: url)
        Current.settingsStore.offlineDashboardEnabled = true
        Current.connectivity.lastKnownNetworkState = { .init() }
        Current.connectivity.simpleNetworkType = { .wifi }
        XCTAssertNotNil(local.offlineStore(for: url))
        let alternate = try XCTUnwrap(URL(string: "http://192.168.1.42:8123/lovelace/home"))
        XCTAssertNil(local.offlineStore(for: alternate))
        XCTAssertNotNil(controller(for: alternate).offlineStore(for: alternate))
        let remote = try XCTUnwrap(URL(string: "http://example.invalid/lovelace/home"))
        XCTAssertNil(controller(for: remote).offlineStore(for: remote))
        XCTAssertNil(controller(for: url, networks: ["Home"]).offlineStore(for: url))
        Current.connectivity.simpleNetworkType = { .cellular }
        XCTAssertNil(local.offlineStore(for: url))
    }

    func testWebKitReadsDashboardWithoutFrontendMessage() async throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        defer {
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
            OfflineDashboard.Store.clear(serverID: id)
        }
        let url = try XCTUnwrap(URL(string: address))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: URL(string: "https://example.invalid"), for: .external)
        }
        let controller = WebViewController(server: server)
        let web = WKWebView(frame: .init(x: 0, y: 0, width: 375, height: 812))
        controller.webView = web
        controller.isSceneActive = { _ in true }
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        prefs.set(false, forKey: "offlineDashboardPreviewEnabled")
        controller.connectionState = .loaded
        XCTAssertNil(controller.dashboardCaptureTask)
        web.loadHTMLString("""
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
          body { background:#101115; margin:0; color:white; font:600 16px -apple-system }
          hui-view { padding:72px 10px 0; text-align:center }
        </style>
        <home-assistant></home-assistant>
        <script>
        Object.defineProperty(document, 'hidden', {value: false});
        let node = document.querySelector('home-assistant');
        for (const tag of ['home-assistant-main','ha-panel-lovelace','hui-root','hui-view']) {
          const child = document.createElement(tag);
          node.attachShadow({mode:'open'}).append(child);
          node = child;
        }
        node.style.display='block';
        node.innerHTML='<h2>Home</h2>';
        window.view = node;
        node.lovelace = {editMode:false};
        node.hass = {user:{}, connected:true, connection:{connected:true}, panelUrl:'lovelace',
          panels:{lovelace:{component_name:'lovelace',url_path:'lovelace'}},
          states:{'sensor.temp':{attributes:{friendly_name:'Kitchen'}, state:'22 °C'}},
          formatEntityState: state => state.state};
        const heading = {type:'custom:mushroom-title-card'};
        const unknown = document.createElement('hui-card');
        unknown.config = {type:'custom:unlisted-lock-card'};
        const lock = document.createElement('unlisted-lock-card');
        lock.attachShadow({mode:'open'}).innerHTML =
          '<div style="background:#24252c;border-radius:20px;padding:24px">Open · Locked</div>';
        unknown.append(lock);
        node.append(unknown);
        node._config = {title:'Home',cards:[unknown.config,heading,{type:'tile',entity:'sensor.temp'},
          {type:'sensor',entity:'sensor.temp',visibility:[{}]}, {type:'camera',entity:'camera.private'}]};
        const wrapper = document.createElement('hui-card');
        wrapper.config = heading;
        node.append(wrapper);
        const card = document.createElement('mushroom-title-card');
        wrapper.append(card);
        card.attachShadow({mode:'open'}).innerHTML='<ha-card><span class="title">Upstairs</span></ha-card>';
        </script>
        """, baseURL: url)
        let deadline = Date().addingTimeInterval(10)
        while web.isLoading, Date() < deadline {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        XCTAssertFalse(web.isLoading)
        XCTAssertEqual(web.url, url)
        await controller.captureDashboard()
        controller.restoreOfflineDashboard(for: url)
        XCTAssertNil(state.offlineRead)
        Current.settingsStore.offlineDashboardEnabled = true
        controller.scheduleDashboardCapture()
        XCTAssertNotNil(controller.dashboardCaptureTask)
        let timeout = Date().addingTimeInterval(5)
        repeat {
            try await Task.sleep(nanoseconds: 100_000_000)
            controller.restoreOfflineDashboard(for: url)
            await state.offlineRead?.value
        } while state.offlineDashboard == nil && Date() < timeout
        let saved = try XCTUnwrap(state.offlineDashboard)
        XCTAssertEqual(saved.dashboard.items.map(\.name), ["Upstairs", "Kitchen"])
        XCTAssertEqual(saved.dashboard.items.last?.value, "22 °C")
        let picture = try XCTUnwrap(state.dashboardImage)
        XCTAssertEqual(picture.size.width / picture.size.height, 375.0 / 812.0, accuracy: 0.002)
        let attachment = XCTAttachment(image: picture)
        attachment.name = "RenderedDashboard"
        attachment.lifetime = .keepAlways
        add(attachment)
        let rendered = ImageRenderer(
            content: OfflineDashboardView(
                entry: saved,
                preview: picture,
                retry: nil,
                dismiss: {}
            )
            .environment(\.colorScheme, .dark)
            .frame(width: 375, height: 812)
        )
        let displayed = try XCTUnwrap(rendered.uiImage)
        XCTAssertEqual(displayed.size, CGSize(width: 375, height: 812))
        let displayedAttachment = XCTAttachment(image: displayed)
        displayedAttachment.name = "VisiblePreview"
        displayedAttachment.lifetime = .keepAlways
        add(displayedAttachment)
        _ = try await web.evaluateJavaScript("""
        view._config.title='Private';
        document.body.append(document.createElement('dialog'));
        document.querySelector('dialog').showModal()
        """)
        await controller.captureDashboard()
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.offlineDashboard, saved)
        _ = try await web.evaluateJavaScript("document.querySelector('dialog').close()")
        _ = try await web.evaluateJavaScript("view.lovelace.editMode=true; view._config.title='Private'")
        await controller.captureDashboard()
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.offlineDashboard, saved)
        _ = try await web.evaluateJavaScript("""
        view.lovelace.editMode=false;
        view._config.cards=[view.firstElementChild.nextElementSibling.config];
        view._config.title='Unknown'
        """)
        await controller.captureDashboard()
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.offlineDashboard?.dashboard.title, "Unknown")
        XCTAssertTrue(try XCTUnwrap(state.offlineDashboard).dashboard.items.isEmpty)
        XCTAssertNotNil(state.dashboardImage)
        controller.connectionState = .disconnected
        XCTAssertNil(controller.dashboardCaptureTask)
        Current.settingsStore.offlineDashboardEnabled = false
        controller.restoreOfflineDashboard(for: url)
        XCTAssertNil(state.offlineDashboard)
        XCTAssertNil(state.dashboardImage)
    }

    func testPreviewCannotCrossSessionsOrOutliveTheSummary() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        let bytes = Data(repeating: 1, count: 250_000)
        let now = Date()
        source.save(payload, preview: bytes, now: now)
        let saved = await source.read(now: now)
        XCTAssertEqual(saved?.preview?.count, bytes.count)
        let other = await store(login: "other")?.read(now: now)
        XCTAssertNil(other)
        let expired = await source.read(now: now.addingTimeInterval(86400))
        XCTAssertNil(expired)
        source.save(payload, preview: Data(repeating: 1, count: 2_500_001))
        let oversized = await source.read()
        XCTAssertNotNil(oversized)
        XCTAssertNil(oversized?.preview)
    }

    func testRotationPreservesBothPicturesAndNeverShowsTheOtherOrientation() async throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        defer {
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
            OfflineDashboard.Store.clear(serverID: id)
        }
        Current.settingsStore.offlineDashboardEnabled = true
        let url = try XCTUnwrap(URL(string: address))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: URL(string: "https://example.invalid"), for: .external)
        }
        let controller = WebViewController(server: server)
        let state = WebFrontendOverlayState()
        let web = DashboardWebView()
        web.page = url
        controller.overlayState = state
        controller.webView = web
        let portrait = CGSize(width: 393, height: 852)
        let landscape = CGSize(width: 852, height: 393)
        func picture(_ size: CGSize) throws -> Data {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
                UIColor.systemBlue.setFill()
                context.fill(CGRect(origin: .zero, size: size))
            }
            return try XCTUnwrap(image.jpegData(compressionQuality: 0.9))
        }
        let tall = try picture(portrait)
        let wide = try picture(landscape)
        web.frame.size = portrait
        let upright = try XCTUnwrap(controller.offlineStore(for: url))
        // An older version wrote its last picture in either orientation to a single file.
        upright.save(payload, preview: wide)
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertNil(state.dashboardImage)
        upright.save(payload, preview: tall)
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.dashboardImage?.size, portrait)

        web.frame.size = landscape
        controller.updateDashboardViewport()
        await state.offlineRead?.value
        XCTAssertNil(state.dashboardImage)
        XCTAssertNil(state.offlineDashboard)
        let sideways = try XCTUnwrap(controller.offlineStore(for: url))
        XCTAssertNotEqual(upright, sideways)
        sideways.save(payload, preview: wide)
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.dashboardImage?.size, landscape)

        for size in [portrait, landscape, portrait] {
            web.frame.size = size
            controller.updateDashboardViewport()
            await state.offlineRead?.value
            XCTAssertEqual(state.dashboardImage?.size, size)
        }
        // A rotation while a read is in flight must supersede that read.
        web.frame.size = landscape
        controller.updateDashboardViewport()
        web.frame.size = portrait
        controller.updateDashboardViewport()
        await state.offlineRead?.value
        XCTAssertEqual(state.dashboardImage?.size, portrait)
        OfflineDashboard.Store.clear(serverID: id)
        let uprightAfterClear = await upright.read()
        let sidewaysAfterClear = await sideways.read()
        XCTAssertNil(uprightAfterClear)
        XCTAssertNil(sidewaysAfterClear)
    }

    func testViewportMatchingAllowsStatusBarChangesButRejectsRotationAndSplitView() {
        let portrait = CGSize(width: 393, height: 852)
        let landscape = CGSize(width: 852, height: 393)
        XCTAssertTrue(OfflineDashboardView.matches(CGSize(width: 1179, height: 2556), viewport: portrait))
        XCTAssertTrue(OfflineDashboardView.matches(portrait, viewport: .init(width: 393, height: 790)))
        XCTAssertFalse(OfflineDashboardView.matches(landscape, viewport: portrait))
        XCTAssertFalse(OfflineDashboardView.matches(portrait, viewport: landscape))
        XCTAssertFalse(OfflineDashboardView.matches(portrait, viewport: .init(width: 520, height: 650)))
        XCTAssertFalse(OfflineDashboardView.matches(.zero, viewport: .zero))
    }

    func testBridgeRestoresThenClearsOnAuthFailureAndOptOut() async throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        defer {
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
            OfflineDashboard.Store.clear(serverID: id)
        }
        Current.settingsStore.offlineDashboardEnabled = true
        XCTAssertEqual(WebViewExternalBusMessage.configResult["offlineDashboard"] as? Bool, true)
        let url = try XCTUnwrap(URL(string: address))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: URL(string: "https://example.invalid"), for: .external)
        }
        let controller = WebViewController(server: server)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        let web = DashboardWebView()
        web.page = url
        controller.webView = web
        let bridge = WebViewExternalMessageHandler(improvManager: ImprovManager.shared)
        bridge.webViewController = controller
        let message: [String: Any] = ["id": 1, "type": "frontend/offline_dashboard", "payload": payload]
        bridge.handleExternalMessage(message)
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertNil(state.offlineDashboard)
        controller.connectionState = .loaded
        bridge.handleExternalMessage(message)
        controller.connectionState = .unknown
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.offlineDashboard?.dashboard.title, "Home")
        controller.restoreOfflineDashboard(for: url)
        controller.connectionState = .authInvalid
        await Task.yield()
        XCTAssertNil(state.offlineDashboard)
        controller.connectionState = .unknown
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertNil(state.offlineDashboard)
        Current.settingsStore.offlineDashboardEnabled = false
        XCTAssertFalse(Current.settingsStore.offlineDashboardEnabled)
        controller.restoreOfflineDashboard(for: url)
        XCTAssertNil(state.offlineRead)
    }

    func testWebKitDeliversSummaryOnlyFromMainFrame() async throws {
        let prefs = Current.settingsStore.prefs
        let previous = prefs.object(forKey: "offlineDashboardPreviewEnabled")
        defer {
            prefs.set(previous, forKey: "offlineDashboardPreviewEnabled")
            OfflineDashboard.Store.clear(serverID: id)
        }
        Current.settingsStore.offlineDashboardEnabled = true
        let url = try XCTUnwrap(URL(string: address))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: URL(string: "https://example.invalid"), for: .external)
        }
        let controller = WebViewController(server: server)
        let state = WebFrontendOverlayState()
        controller.overlayState = state
        controller.connectionState = .loaded
        let handler = controller.webViewScriptMessageHandler
        handler.isAppInBackground = { false }
        let config = WKWebViewConfiguration()
        config.userContentController.add(handler, name: "externalBus")
        let web = WKWebView(frame: .init(x: 0, y: 0, width: 375, height: 812), configuration: config)
        controller.webView = web
        let script = """
        function send(title) {
          window.webkit.messageHandlers.externalBus.postMessage({
            id: 1, type: 'frontend/offline_dashboard',
            payload: { title, path: '/lovelace/home', items: [{name:'Kitchen',value:'22 °C'}] }
          });
        }
        """
        web.loadHTMLString("""
        <script>\(script) send('Main');</script>
        <iframe srcdoc="<script>\(script) send('Child');</script>"></iframe>
        """, baseURL: url)
        let deadline = Date().addingTimeInterval(10)
        while web.isLoading, Date() < deadline {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        XCTAssertFalse(web.isLoading)
        XCTAssertEqual(web.url, url)
        controller.restoreOfflineDashboard(for: url)
        await state.offlineRead?.value
        XCTAssertEqual(state.offlineDashboard?.dashboard.title, "Main")
    }

    private var customDashboard: [String: Any] {
        let items: [[String: Any]] = [
            [
                "kind": "heading",
                "name": "Downstairs",
                "value": "Today",
                "layout": ["start": 1, "span": 12, "height": 96],
            ],
            ["kind": "mushroom", "name": "Kitchen", "value": "59%", "symbol": "light", "active": true],
            [
                "kind": "bubble",
                "name": "Fan",
                "value": "off",
                "symbol": "power",
                "layout": ["start": 1, "span": 12, "height": 50],
            ],
            ["kind": "button", "name": "Bedroom", "value": "22 °C", "layout": ["start": 1, "span": 12, "height": 72]],
            [
                "kind": "graph", "name": "Temperature", "value": "22 °C", "symbol": "temperature",
                "curve": [
                    0, 389, 10, 357, 19, 325, 29, 292, 38, 260, 48, 228, 58, 197, 67, 169,
                    77, 142, 88, 118, 98, 97, 108, 78, 119, 62, 130, 49, 140, 38, 151, 29,
                    162, 22, 173, 15, 183, 10, 194, 5, 205, 2, 216, 1, 227, 0, 238, 1,
                    249, 5, 259, 10, 270, 19, 281, 29, 292, 42, 302, 57, 313, 74, 323, 93,
                    334, 113, 344, 134, 354, 156, 364, 179, 375, 203, 385, 228, 395, 253, 405, 280,
                    415, 307, 425, 333, 435, 359, 445, 384, 455, 407, 465, 430, 476, 452, 486, 473,
                    496, 493, 507, 513, 517, 533, 527, 554, 538, 576, 548, 599, 558, 623, 568, 648,
                    578, 674, 588, 701, 598, 728, 608, 754, 618, 780, 628, 804, 639, 828, 649, 851,
                    659, 872, 669, 893, 680, 913, 690, 932, 701, 948, 711, 962, 722, 974, 733, 984,
                    744, 992, 755, 997, 765, 999, 776, 1000, 787, 999, 798, 997, 809, 993, 820, 989,
                    831, 983, 841, 976, 852, 968, 863, 959, 874, 949, 884, 937, 895, 925, 906, 911,
                    916, 896, 927, 880, 937, 863, 948, 845, 958, 826, 969, 807, 979, 788, 990, 769,
                    1000, 750,
                ],
                "trend": [35, 24, 13, 6, 2, 0, 0, 6, 14, 24, 36, 46, 54, 64, 76, 86, 94, 99, 100, 99, 95, 90, 83, 75],
                "layout": ["start": 1, "span": 12, "height": 189, "accent": 0xFF9800, "icon": "thermometer",
                           "iconColor": 0x44739E] as [String: Any],
            ],
            [
                "kind": "graph", "name": "Climate · Balcony", "value": "19 °C",
                "curve": [
                    0, 500, 7, 470, 12, 440, 18, 410, 24, 379, 32, 350, 45, 333, 62, 333,
                    79, 333, 93, 319, 100, 290, 106, 260, 112, 230, 118, 199, 124, 170, 131, 140,
                    137, 110, 143, 79, 149, 49, 156, 20, 168, 0, 185, 0, 202, 0, 219, 0,
                    236, 0, 253, 0, 270, 0, 287, 0, 304, 0, 321, 0, 338, 5, 345, 33,
                    351, 64, 356, 94, 361, 125, 368, 155, 382, 167, 399, 167, 416, 167, 428, 188,
                    435, 217, 441, 248, 447, 278, 453, 308, 459, 338, 466, 368, 472, 398, 477, 428,
                    484, 458, 491, 487, 506, 500, 523, 500, 540, 500, 552, 519, 559, 548, 566, 578,
                    571, 608, 577, 639, 584, 668, 590, 698, 596, 728, 602, 759, 608, 789, 615, 818,
                    629, 833, 646, 833, 663, 833, 675, 852, 681, 882, 687, 912, 692, 943, 698, 973,
                    707, 1000, 724, 1000, 741, 1000, 758, 1000, 775, 1000, 792, 1000, 809, 1000, 826, 1000,
                    843, 1000, 860, 1000, 877, 999, 886, 971, 892, 941, 897, 910, 902, 880, 909, 850,
                    921, 833, 938, 833, 955, 833, 968, 816, 976, 787, 982, 757, 988, 727, 993, 696,
                    1000, 667,
                ],
                "trend": [50, 34, 32, 14, 0, 0, 0, 0, 5, 17, 22, 43, 50, 58, 79, 83, 96, 100, 100, 100, 99, 85, 83, 67],
                "layout": ["start": 1, "span": 12, "height": 345, "accent": 0xFF9800, "apex": true,
                           "ticks": ["23", "22", "21", "20", "19", "18", "17"],
                           "times": ["03:00", "12:00"]] as [String: Any],
            ],
            ["kind": "chip", "name": "22 °C", "value": ""],
            ["kind": "mushroom", "name": "Living room", "value": "Reading", "symbol": "lamp"],
            ["kind": "button", "name": "Lamp only", "value": "", "layout": ["start": 1, "span": 12, "height": 52]],
        ]
        return payload.merging(["items": items]) { _, value in value }
    }

    func testCustomDashboardRestoresOnlyBoundedDisplayData() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        source.save(customDashboard)
        let stored = await source.read()
        let rows = try XCTUnwrap(stored?.dashboard.items)
        XCTAssertEqual(rows.count, 9)
        XCTAssertEqual(rows[1].symbol, .light)
        XCTAssertEqual(rows[1].active, true)
        XCTAssertEqual(rows[2].kind, .bubble)
        XCTAssertEqual(rows[5].trend?.count, 24)
        XCTAssertEqual(rows[4].curve?.count, 194)
        XCTAssertEqual(rows[5].curve?.count, 194)
        XCTAssertEqual(rows[4].layout?.icon, "thermometer")
        XCTAssertEqual(rows[4].layout?.iconColor, 0x44739E)
        XCTAssertEqual(rows[5].layout?.ticks?.last, "17")
        XCTAssertEqual(rows[5].layout?.accent, 0xFF9800)
        XCTAssertEqual(rows[7].symbol, .lamp)
        for points in [[0], [-1, 50], [0, 101], Array(repeating: 1, count: 33)] {
            let item: [String: Any] = ["kind": "graph", "name": "Hall", "value": "20", "trend": points]
            source.save(payload.merging(["items": [item]]) { _, value in value })
            let invalid = await source.read()
            XCTAssertNil(invalid)
        }
    }

    func testRejectsBrokenCurveCoordinatesAndStillReadsOlderSparklines() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        let item: [String: Any] = ["kind": "graph", "name": "Room", "value": "20 °C", "trend": [0, 100]]
        source.save(payload.merging(["items": [item]]) { _, value in value })
        let old = await source.read()
        XCTAssertEqual(old?.dashboard.items.first?.trend, [0, 100])
        XCTAssertNil(old?.dashboard.items.first?.curve)
        for points in [
            [0, 0],
            [1, 0, 1000, 0],
            [0, 0, 1000, 0, 1],
            [0, 0, 1000, 1001],
            [0, 0, 801, 0, 800, 1, 1000, 1],
            Array(repeating: 0, count: 196),
        ] {
            let broken = item.merging(["curve": points]) { _, value in value }
            source.save(payload.merging(["items": [broken]]) { _, value in value })
            let invalid = await source.read()
            XCTAssertNil(invalid)
        }
    }

    func testRejectsUnboundedGeometryAndAxisLabels() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        let base: [String: Any] = ["start": 1, "span": 12, "height": 56]
        let changes: [[String: Any]] = [
            ["radius": 49], ["radius": -1], ["surface": 0xFFFFFF], ["textColor": 0x202020],
            ["surface": 0xFFEEFF, "textColor": 0xEEEEEE], ["surface": 0x1000000, "textColor": 0],
            ["start": 0], ["span": 13], ["start": 12], ["height": 521], ["height": 0],
            ["icon": "../lamp"], ["icon": "mdi:lamp"], ["icon": ""], ["iconColor": -1],
            ["accent": 0x1000000], ["ticks": Array(repeating: "1", count: 13)],
            ["times": [String(repeating: "x", count: 33)]],
        ]
        for change in changes {
            let item: [String: Any] = [
                "kind": "graph",
                "name": "Kitchen",
                "value": "20 °C",
                "layout": base.merging(change) { _, value in value },
            ]
            source.save(payload.merging(["items": [item]]) { _, value in value })
            let invalid = await source.read()
            XCTAssertNil(invalid)
        }
    }

    private func themedDashboard(dark: Bool) -> [String: Any] {
        func card(
            _ name: String,
            _ value: String,
            _ icon: String,
            _ start: Int,
            _ light: Int,
            _ ink: Int
        ) -> [String: Any] {
            let layout: [String: Any] = [
                "start": start,
                "span": 6,
                "height": 110,
                "surface": dark ? ink : light,
                "textColor": dark ? light : ink,
                "radius": 22,
                "icon": icon,
            ]
            return ["kind": "button", "name": name, "value": value, "layout": layout]
        }
        let items: [[String: Any]] = [
            ["kind": "heading", "name": "Wohnzimmer", "value": "Erdgeschoss"],
            card("Deckenlicht", "59 %", "ceiling-light", 1, 0xFFF0CF, 0x804511),
            card("Temperatur", "22 °C", "thermometer", 7, 0xDDF5EE, 0x145649),
            card("Luftfeuchte", "51 %", "water-percent", 1, 0xE2EFFF, 0x214E86),
            card("Musik", "Pausiert", "speaker", 7, 0xEEE7FC, 0x563A85),
            ["kind": "mushroom", "name": "Stehlampe", "value": "Leselicht", "symbol": "lamp", "active": true],
            ["kind": "bubble", "name": "Ventilator", "value": "Aus", "symbol": "fan"],
            [
                "kind": "graph",
                "name": "Stromverbrauch",
                "value": "328 W",
                "symbol": "meter",
                "trend": [84, 82, 77, 65, 53, 48, 47, 53, 60, 69, 71, 66, 49, 28, 19, 17, 26, 43, 61, 70, 71, 67, 61,
                          55],
                "layout": ["start": 1, "span": 12, "height": 185, "accent": 0x16A3CB, "radius": 18],
            ],
        ]
        return payload.merging(["title": "Zuhause", "items": items]) { _, value in value }
    }

    func testThemedCardsPreserveLegiblePairsAndRoundCorners() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        for dark in [false, true] {
            source.save(themedDashboard(dark: dark))
            let saved = await source.read()
            let palette = try XCTUnwrap(saved?.dashboard.items[2].layout)
            XCTAssertEqual(palette.surface, dark ? 0x145649 : 0xDDF5EE)
            XCTAssertEqual(palette.textColor, dark ? 0xDDF5EE : 0x145649)
            XCTAssertEqual(palette.radius, 22)
        }
    }

    func testLayoutAdaptsToRotationAndAccessibilityText() async throws {
        let source = try XCTUnwrap(store())
        defer { OfflineDashboard.Store.clear(serverID: id) }
        source.save(customDashboard)
        let saved = await source.read()
        let entry = try XCTUnwrap(saved)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let parent = UIViewController()
        window.rootViewController = parent
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        let host = UIHostingController(rootView: AnyView(EmptyView()))
        // The sizes below describe the available content area, independent of the simulator's notch.
        if #available(iOS 16.4, *) { host.safeAreaRegions = [] }
        parent.addChild(host)
        parent.view.addSubview(host.view)
        host.didMove(toParent: parent)
        let columns: [[String: Any]] = [
            [
                "kind": "button",
                "name": "Office",
                "value": "On",
                "symbol": "light",
                "layout": ["start": 1, "span": 6, "height": 80],
            ],
            [
                "kind": "button",
                "name": "Kitchen",
                "value": "Off",
                "symbol": "light",
                "layout": ["start": 7, "span": 6, "height": 80],
            ],
            ["kind": "mushroom", "name": "Temperature in the upstairs living room", "value": "21 °C"],
        ]
        source.save(payload.merging(["items": columns, "sections": true]) { _, value in value })
        let section = await source.read()
        let sectionEntry = try XCTUnwrap(section)
        XCTAssertEqual(sectionEntry.dashboard.sections, true)
        XCTAssertEqual(sectionEntry.dashboard.items[1].layout?.start, 7)
        for size in [
            CGSize(width: 375, height: 812),
            CGSize(width: 812, height: 375),
            CGSize(width: 390, height: 1230),
            CGSize(width: 320, height: 568), CGSize(width: 428, height: 650),
            CGSize(width: 393, height: 852), CGSize(width: 430, height: 932),
        ] {
            let landscape = size.width > size.height
            let dark = landscape || size.width == 430
            var selected = size.width == 428 || size.width == 320 ? sectionEntry : entry
            if size.width == 393 || size.width == 430 {
                source.save(themedDashboard(dark: dark))
                let savedTheme = await source.read()
                selected = try XCTUnwrap(savedTheme)
            }
            let view = OfflineDashboardView(entry: selected, retry: landscape ? {} : nil, dismiss: {})
                .environment(\.colorScheme, dark ? .dark : .light)
                .environment(\.dynamicTypeSize, landscape ? .accessibility1 : .large)
                .frame(width: size.width, height: size.height)
            host.rootView = AnyView(view)
            host.overrideUserInterfaceStyle = dark ? .dark : .light
            host.view.frame = CGRect(origin: .zero, size: size)
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
            // Let the updated SwiftUI display list commit before capturing the resized scroll view.
            await withCheckedContinuation { continuation in
                CATransaction.begin()
                CATransaction.setCompletionBlock { continuation.resume() }
                host.view.setNeedsDisplay()
                CATransaction.commit()
            }
            host.view.layoutIfNeeded()
            // ImageRenderer cannot render UIScrollView or UIActivityIndicatorView.
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
                XCTAssertTrue(host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true))
            }
            XCTAssertEqual(image.size, size)
            let attachment = XCTAttachment(image: image)
            switch Int(size.width) {
            case 390: attachment.name = "Full"
            case 320: attachment.name = "Narrow"
            case 428: attachment.name = "Columns"
            case 393: attachment.name = "Theme"
            case 430: attachment.name = "ThemeDark"
            default: attachment.name = landscape ? "Landscape" : "Portrait"
            }
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }

    private final class DashboardWebView: WKWebView {
        var page: URL?
        override var url: URL? { page }
    }
}
