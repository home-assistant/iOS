@testable import HomeAssistant
@testable import Shared
import SharedTesting
import WebKit
import XCTest

@MainActor
final class DashboardPreviewWebKitTests: XCTestCase {
    // Match the open shadow roots of the real panel, including an unknown custom card.
    private let document = """
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>body { margin:0; background:#101115; color:white; font:600 16px -apple-system }</style>
    <home-assistant></home-assistant>
    <script>
    let parentNode = document.querySelector('home-assistant');
    for (const tag of ['home-assistant-main','ha-panel-lovelace','hui-root','hui-view']) {
      const child = document.createElement(tag);
      parentNode.attachShadow({mode:'open'}).append(child);
      parentNode = child;
    }
    const view = parentNode;
    view.style.display = 'block';
    view.innerHTML = '<h2 style="margin:72px 18px 22px">Home</h2><hui-card style="display:block"></hui-card>';
    view.lovelace = { editMode:false };
    view._config = { cards:[{type:'custom:unlisted-lock-card'}] };
    const hass = {
      connected:true, connection:{connected:true}, user:{}, panelUrl:'family-room',
      panels:{'family-room':{component_name:'lovelace',url_path:'family-room'}}
    };
    Object.defineProperty(hass, 'states', {get() { throw new Error('No entity reads'); }});
    view.hass = hass;
    const card = document.createElement('unlisted-lock-card');
    view.querySelector('hui-card').append(card);
    const inside = card.attachShadow({mode:'open'});
    inside.innerHTML = '<div style="background:#087f4a;border-radius:20px;margin:12px;padding:24px">Front door · Locked</div>';
    </script>
    """

    func testALateSnapshotCannotWinAfterTheDeadline() async {
        var complete: (@Sendable (Bool?) -> Void)?
        let result: Bool? = await WebViewController.webKitReply(by: .now + .milliseconds(50)) {
            complete = $0
        }
        XCTAssertNil(result)
        complete?(true)
        let elapsed: Bool? = await WebViewController.webKitReply(by: .now - .seconds(1)) { _ in
            XCTFail("No more work should be sent to a stalled process")
        }
        XCTAssertNil(elapsed)
        let missing: Bool? = await WebViewController.webKitReply { $0(nil) }
        XCTAssertNil(missing)
    }

    func testCancellationDoesNotWaitForWebKitToReply() async {
        let started = expectation(description: "Capture started")
        let finished = expectation(description: "Capture cancelled")
        let task = Task {
            let image: UIImage? = await WebViewController.webKitReply(by: .now + .seconds(60)) { _ in
                started.fulfill()
            }
            XCTAssertNil(image)
            finished.fulfill()
        }
        await fulfillment(of: [started], timeout: 5)
        task.cancel()
        await fulfillment(of: [finished], timeout: 5)
    }

    func testBlankFramesCannotReplaceASavedDashboard() {
        let rect = CGRect(x: 0, y: 0, width: 390, height: 844)
        let renderer = UIGraphicsImageRenderer(bounds: rect)
        for color in [UIColor.black, .white, .clear, .systemBlue] {
            let frame = renderer.image { context in
                color.setFill()
                context.fill(rect)
            }
            XCTAssertNil(WebViewController.dashboardJPEG(frame, viewport: rect.size))
        }
        let card = renderer.image { context in
            UIColor.white.setFill()
            context.fill(rect)
            UIColor.darkGray.setFill()
            context.fill(CGRect(x: 8, y: 72, width: 172, height: 60))
        }
        XCTAssertNotNil(WebViewController.dashboardJPEG(card, viewport: rect.size))
        XCTAssertNil(WebViewController.dashboardJPEG(card, viewport: .zero))
        XCTAssertNil(WebViewController.dashboardJPEG(card, viewport: CGSize(width: 844, height: 390)))
    }

    func testFractionalSnapshotHasNoUnpaintedEdgeInEitherOrientation() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        for (window, frame, content) in [
            (CGSize(width: 402, height: 874), CGSize(width: 1178, height: 2560), CGSize(width: 1177, height: 2560)),
            (CGSize(width: 874, height: 402), CGSize(width: 2560, height: 1178), CGSize(width: 2560, height: 1177)),
            (CGSize(width: 320, height: 1366), CGSize(width: 600, height: 2560), CGSize(width: 599, height: 2560)),
        ] {
            let image = UIGraphicsImageRenderer(size: frame, format: format).image { context in
                UIColor.white.setFill()
                context.fill(CGRect(origin: .zero, size: content))
                UIColor.darkGray.setFill()
                context.fill(CGRect(x: 70, y: 150, width: content.width / 2, height: 200))
            }
            let data = try XCTUnwrap(WebViewController.dashboardJPEG(image, viewport: window))
            let saved = try XCTUnwrap(UIImage(data: data))
            XCTAssertEqual(saved.size, content)
            XCTAssertTrue(
                DashboardPreviewStore.Preview(image: saved, savedAt: Date(), windowSize: window)
                    .matches(window)
            )
        }
    }

    // WebKit can throttle a hidden web view indefinitely. Keep the fixture on screen
    // and wait for an actual paint, including for the JavaScript-only checks.
    private func loadDashboard(at url: URL) async throws -> (UIWindow, WKWebView) {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let web = WKWebView(frame: window.bounds)
        window.rootViewController = UIViewController()
        window.rootViewController?.view.addSubview(web)
        window.isHidden = false
        web.loadHTMLString(document, baseURL: url)
        let loaded = expectation(for: NSPredicate { object, _ in
            guard let page = object as? WKWebView else { return false }
            return !page.isLoading && page.url == url
        }, evaluatedWith: web)
        await fulfillment(of: [loaded], timeout: 60)
        let painted = expectation(description: "Dashboard painted")
        web.callAsyncJavaScript(
            "return new Promise(done => requestAnimationFrame(() => requestAnimationFrame(() => done(true))))",
            arguments: [:], in: nil, in: .page
        ) { result in
            if case let .failure(error) = result { XCTFail(error.localizedDescription) }
            painted.fulfill()
        }
        await fulfillment(of: [painted], timeout: 10)
        return (window, web)
    }

    // The title alone makes a frame non-blank. Only the custom card paints this green.
    private func containsCustomCard(_ image: UIImage) throws -> Bool {
        let side = 32
        let bitmap = try XCTUnwrap(CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        try bitmap.draw(XCTUnwrap(image.cgImage), in: CGRect(x: 0, y: 0, width: side, height: side))
        let bytes = try XCTUnwrap(bitmap.data).assumingMemoryBound(to: UInt8.self)
        return stride(from: 0, to: side * side * 4, by: 4).contains { offset in
            Int(bytes[offset + 1]) - Int(bytes[offset]) > 80 && bytes[offset + 2] < 100
        }
    }

    func testRealWebViewCapturesCustomCardsWithoutReadingStates() async throws {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }
        let id = UUID().uuidString
        let url = try XCTUnwrap(URL(string: "https://example.invalid/family-room/0"))
        let server = Server.fake(identifier: .init(rawValue: id)) {
            $0.connection.set(address: url, for: .external)
        }
        let controller = WebViewController(server: server)
        let state = WebFrontendOverlayState()
        let (window, web) = try await loadDashboard(at: url)
        let size = window.bounds.size
        controller.webView = web
        controller.isSceneActive = { _ in true }
        controller.overlayState = state
        defer {
            controller.dashboardCaptureTask?.cancel()
            state.resetDashboard()
            window.isHidden = true
            window.rootViewController = nil
            DashboardPreviewStore.clear(serverID: id)
        }
        controller.connectionState = .loaded
        XCTAssertNil(controller.dashboardCaptureTask)
        Current.settingsStore.dashboardPreviewEnabled = true
        let store = try XCTUnwrap(controller.dashboardStore(for: url))
        // Closing more-info schedules one pass after layout and one for lazy cards.
        _ = try await web.evaluateJavaScript("""
        let passes = 0;
        Object.defineProperty(view, 'hass', { configurable: true, get() { passes++; return hass; } });
        true
        """)
        controller.setOnscreenEntity(entityId: "lock.front_door")
        controller.clearOnscreenEntity(entityId: "lock.front_door")
        let scheduled = try XCTUnwrap(controller.dashboardCaptureTask)
        await scheduled.value
        let passes = try await web.evaluateJavaScript("passes") as? Int
        XCTAssertEqual(passes, 4)
        let read = await store.read()
        let picture = try XCTUnwrap(read)
        XCTAssertTrue(picture.matches(size))
        XCTAssertTrue(try containsCustomCard(picture.image))
        XCTAssertLessThanOrEqual(max(picture.image.size.width, picture.image.size.height), 2561)
        let attachment = XCTAttachment(image: picture.image)
        attachment.name = "Custom card"
        attachment.lifetime = .keepAlways
        add(attachment)

        // The second check must catch a dialog that opens while takeSnapshot is in flight.
        _ = try await web.evaluateJavaScript("""
        let reads = 0;
        Object.defineProperty(view, 'hass', {get() {
          if (++reads === 2) {
            inside.append(document.createElement('dialog'));
            inside.querySelector('dialog').showModal();
          }
          return hass;
        }});
        true
        """)
        await controller.captureDashboard()
        let afterDialog = await store.read()
        XCTAssertEqual(afterDialog?.savedAt, picture.savedAt)
        let checks = try await web.evaluateJavaScript("reads") as? Int
        XCTAssertEqual(checks, 2)
    }

    func testEditingOverlaysAndEmbeddedPagesAreExcluded() async throws {
        let scriptURL = try XCTUnwrap(Bundle.main.url(forResource: "DashboardPreview", withExtension: "js"))
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let url = try XCTUnwrap(URL(string: "https://example.invalid/family-room/0"))
        let (window, web) = try await loadDashboard(at: url)
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        for (setup, reset) in [
            (
                "document.body.appendChild(document.createElement('div')).id = 'ha-launch-screen'",
                "document.getElementById('ha-launch-screen').remove()"
            ),
            ("view.lovelace.editMode = true", "view.lovelace.editMode = false"),
            ("view._config.subview = true", "view._config.subview = false"),
            ("hass.connected = false", "hass.connected = true"),
            ("hass.panelUrl = 'config'", "hass.panelUrl = 'family-room'"),
            (
                "card.replaceWith(document.createElement('hui-error-card'))",
                "view.querySelector('hui-card').replaceChildren(card)"
            ),
            (
                "const pending = document.createElement('ha-skeleton-overlay'); pending.loading = true; card.replaceWith(pending); pending.append(card)",
                "view.querySelector('hui-card').replaceChildren(card)"
            ),
            (
                "pending.loading = false; card.replaceWith(pending); pending.append(card); pending.attachShadow({mode:'open'}).innerHTML = '<div role=progressbar></div>'",
                "view.querySelector('hui-card').replaceChildren(card)"
            ),
            (
                "pending.shadowRoot.innerHTML = ''; card.replaceWith(pending); pending.append(card); card.animate([{opacity:0},{opacity:1}], 30000)",
                "card.getAnimations()[0].cancel(); view.querySelector('hui-card').replaceChildren(card)"
            ),
            (
                "inside.innerHTML = '<hui-error-card style=\"display:block\">Configuration error</hui-error-card>'",
                "inside.firstChild.style.display = 'none'"
            ),
            ("inside.innerHTML = '<input type=password>'", "inside.innerHTML = ''"),
            ("inside.innerHTML = '<iframe></iframe>'", "inside.innerHTML = ''"),
            ("inside.innerHTML = '<div aria-modal=true></div>'", "inside.innerHTML = ''"),
            (
                "inside.innerHTML = '<ha-drawer></ha-drawer>'; Object.assign(inside.firstChild, {type:'modal', open:true})",
                "inside.innerHTML = ''"
            ),
        ] {
            let allowed = try await web.evaluateJavaScript(script) as? Bool
            XCTAssertEqual(allowed, true, setup)
            _ = try await web.evaluateJavaScript(setup + ";true")
            let blocked = try await web.evaluateJavaScript(script) as? Bool
            XCTAssertEqual(blocked, false, setup)
            _ = try await web.evaluateJavaScript(reset + ";true")
        }
    }
}
