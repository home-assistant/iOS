import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import UIKit
@preconcurrency import WebKit
import XCTest

@MainActor
final class NativeAudioBridgeScriptTests: XCTestCase {
    private final class Handler: NSObject, WKScriptMessageHandlerWithReply {
        let received: (WKScriptMessage) -> Void

        init(received: @escaping (WKScriptMessage) -> Void) { self.received = received }

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage,
            replyHandler: @escaping (Any?, String?) -> Void
        ) {
            received(message)
            replyHandler(["success": true, "result": ["version": 1, "queue": true]], nil)
        }
    }

    private final class Navigation: NSObject, WKNavigationDelegate {
        let loaded: XCTestExpectation

        init(loaded: XCTestExpectation) { self.loaded = loaded }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            loaded.fulfill()
        }
    }

    func testHTTPPageAndItsFrameHaveIndependentFacadesWithoutRandomUUID() async {
        let received = expectation(description: "Both documents called the public API")
        received.expectedFulfillmentCount = 2
        var documents: Set<String> = []
        var frames: Set<Bool> = []
        let handler = Handler { message in
            let body = message.body as? [String: Any]
            XCTAssertEqual(body?["type"] as? String, "capabilities")
            XCTAssertEqual(body?["version"] as? Int, 1)
            if let id = body?["document_id"] as? String {
                XCTAssertNotNil(UUID(uuidString: id))
                documents.insert(id)
            } else {
                XCTFail("Missing document nonce")
            }
            frames.insert(message.frameInfo.isMainFrame)
            received.fulfill()
        }
        let controller = WKUserContentController()
        controller.addScriptMessageHandler(handler, contentWorld: .page, name: "nativeAudio")
        controller.addUserScript(WKUserScript(
            source: "Object.defineProperty(crypto, 'randomUUID', { value: undefined });",
            injectionTime: .atDocumentStart, forMainFrameOnly: false
        ))
        controller.addUserScript(NativeAudioBridgeScript.userScript)
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        let webView = WKWebView(frame: .zero, configuration: configuration)
        defer {
            webView.stopLoading()
            controller.removeScriptMessageHandler(forName: "nativeAudio", contentWorld: .page)
        }
        webView.loadHTMLString("""
        <html><body><script>
        window.companionAudio.request("capabilities");
        const frame = document.createElement("iframe");
        frame.srcdoc = "<script>window.companionAudio.request('capabilities');<\\/script>";
        document.body.appendChild(frame);
        </script></body></html>
        """, baseURL: URL(string: "http://home.example"))
        await fulfillment(of: [received], timeout: 15)
        XCTAssertEqual(documents.count, 2)
        XCTAssertEqual(frames, [true, false])
    }

    func testTrustedPageCanAuthorizeAndCreateANativeQueue() async throws {
        let server = Server.fake()
        let player = NativeAudioPlayer()
        let store = Current.settingsStore
        let preferred = store.preferNativeAudioPlayer
        let remoteAllowed = store.allowHomeAssistantPlaybackControl
        store.preferNativeAudioPlayer = false
        store.allowHomeAssistantPlaybackControl = false
        let presenter = UIViewController()
        let handler = NativeAudioMessageHandler(
            server: server, webSession: NativeAudioWebSession(), presenter: presenter, player: player
        )
        let controller = WKUserContentController()
        controller.addScriptMessageHandler(handler, contentWorld: .page, name: "nativeAudio")
        controller.addUserScript(NativeAudioBridgeScript.userScript)
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        let webView = WKWebView(frame: .zero, configuration: configuration)
        let loaded = expectation(description: "Trusted page loaded")
        let navigation = Navigation(loaded: loaded)
        webView.navigationDelegate = navigation
        defer {
            webView.stopLoading()
            handler.resetPage()
            player.stop()
            store.preferNativeAudioPlayer = preferred
            store.allowHomeAssistantPlaybackControl = remoteAllowed
            controller.removeScriptMessageHandler(forName: "nativeAudio", contentWorld: .page)
        }
        webView.loadHTMLString("<html></html>", baseURL: URL(string: "http://homeassistant.local:8123"))
        await fulfillment(of: [loaded], timeout: 15)

        let capabilities = try await webView.callAsyncJavaScript(
            "return await window.companionAudio.request('capabilities');", arguments: [:], in: nil, contentWorld: .page
        ) as? [String: Any]
        XCTAssertEqual(capabilities?["version"] as? Int, 1)
        _ = try await webView.callAsyncJavaScript(
            "return await window.companionAudio.request('authorize');", arguments: [:], in: nil, contentWorld: .page
        )
        let state = try await webView.callAsyncJavaScript(
            """
            return await window.companionAudio.request('queue/replace', {
              items: [{ id: 'one', title: 'One' }], autoplay: false
            });
            """,
            arguments: [:], in: nil, contentWorld: .page
        ) as? [String: Any]
        XCTAssertEqual(state?["state"] as? String, "resource_required")
        let sessionID = try XCTUnwrap(state?["session_id"] as? String)
        let checks = try await webView.callAsyncJavaScript(
            """
            const queue = await window.companionAudio.request('queue/get', { session_id: sessionID });
            let remoteError;
            try { await window.companionAudio.request('remote/authorize'); }
            catch (error) { remoteError = error.code; }
            const invalid = await window.webkit.messageHandlers.nativeAudio.postMessage({
              version: 2, type: 'capabilities', payload: {}, document_id: window.companionAudio.documentID
            });
            return { queue, remoteError, versionError: invalid.error.code };
            """,
            arguments: ["sessionID": sessionID], in: nil, contentWorld: .page
        ) as? [String: Any]
        XCTAssertNotNil(checks?["queue"] as? [String: Any])
        XCTAssertEqual(checks?["remoteError"] as? String, "remote_control_disabled")
        XCTAssertEqual(checks?["versionError"] as? String, "unsupported_version")
    }

    func testUntrustedTopPageCannotUseNativeAudioBridge() async throws {
        let player = NativeAudioPlayer()
        let presenter = UIViewController()
        let handler = NativeAudioMessageHandler(
            server: .fake(), webSession: NativeAudioWebSession(), presenter: presenter, player: player
        )
        let controller = WKUserContentController()
        controller.addScriptMessageHandler(handler, contentWorld: .page, name: "nativeAudio")
        controller.addUserScript(NativeAudioBridgeScript.userScript)
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        let webView = WKWebView(frame: .zero, configuration: configuration)
        let loaded = expectation(description: "Untrusted page loaded")
        let navigation = Navigation(loaded: loaded)
        webView.navigationDelegate = navigation
        defer {
            webView.stopLoading()
            handler.resetPage()
            player.stop()
            controller.removeScriptMessageHandler(forName: "nativeAudio", contentWorld: .page)
        }
        webView.loadHTMLString("<html></html>", baseURL: URL(string: "https://other.example"))
        await fulfillment(of: [loaded], timeout: 15)
        let code = try await webView.callAsyncJavaScript(
            """
            try { await window.companionAudio.request('capabilities'); }
            catch (error) { return error.code; }
            return 'unexpected_success';
            """,
            arguments: [:], in: nil, contentWorld: .page
        ) as? String
        XCTAssertEqual(code, "invalid_origin")
    }

    func testInsecureThirdPartyFrameCannotUseNativeAudioBridge() async throws {
        let response = CannedHTTPResponseServer.httpResponse(status: "200 OK", body: """
        <script>
        window.companionAudio.request('capabilities')
          .then(() => parent.postMessage('unexpected_success', '*'))
          .catch(error => parent.postMessage(error.code, '*'));
        </script>
        """)
        let server = try CannedHTTPResponseServer(response: response)
        defer { server.stop() }
        let listeningPort = await server.waitForPort()
        let port = try XCTUnwrap(listeningPort)
        let player = NativeAudioPlayer()
        let presenter = UIViewController()
        let handler = NativeAudioMessageHandler(
            server: .fake(), webSession: NativeAudioWebSession(), presenter: presenter, player: player
        )
        let controller = WKUserContentController()
        controller.addScriptMessageHandler(handler, contentWorld: .page, name: "nativeAudio")
        controller.addUserScript(NativeAudioBridgeScript.userScript)
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        let webView = WKWebView(frame: .zero, configuration: configuration)
        let loaded = expectation(description: "Trusted page loaded")
        let navigation = Navigation(loaded: loaded)
        webView.navigationDelegate = navigation
        defer {
            webView.stopLoading()
            handler.resetPage()
            player.stop()
            controller.removeScriptMessageHandler(forName: "nativeAudio", contentWorld: .page)
        }
        webView.loadHTMLString("<html></html>", baseURL: URL(string: "http://homeassistant.local:8123"))
        await fulfillment(of: [loaded], timeout: 15)
        let code = try await webView.callAsyncJavaScript(
            """
            return await new Promise(resolve => {
              const timeout = setTimeout(() => resolve('timed_out'), 10000);
              window.addEventListener('message', event => {
                clearTimeout(timeout);
                resolve(event.data);
              }, { once: true });
              const frame = document.createElement('iframe');
              frame.src = frameURL;
              document.body.appendChild(frame);
            });
            """,
            arguments: ["frameURL": "http://127.0.0.1:\(port)/"], in: nil, contentWorld: .page
        ) as? String
        XCTAssertEqual(code, "secure_context_required")
        XCTAssertNil(player.owner)
    }

    func testTrustedPageRemoteControlRequiresSettingsAndCanBeRevoked() async throws {
        let previousServers = Current.servers
        let previousCachedApis = Current.cachedApis
        let store = Current.settingsStore
        let preferred = store.preferNativeAudioPlayer
        let remoteAllowed = store.allowHomeAssistantPlaybackControl
        let servers = FakeServerManager()
        let server = servers.addFake()
        Current.servers = servers
        let connection = HAMockConnection()
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        store.preferNativeAudioPlayer = false
        store.allowHomeAssistantPlaybackControl = true
        let player = NativeAudioPlayer.shared
        NativeAudioRemoteController.shared.revoke()
        player.stop()

        let presenter = UIViewController()
        let handler = NativeAudioMessageHandler(
            server: server, webSession: NativeAudioWebSession(), presenter: presenter, player: player
        )
        let controller = WKUserContentController()
        controller.addScriptMessageHandler(handler, contentWorld: .page, name: "nativeAudio")
        controller.addUserScript(NativeAudioBridgeScript.userScript)
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        let webView = WKWebView(frame: .zero, configuration: configuration)
        let loaded = expectation(description: "Trusted page loaded")
        let navigation = Navigation(loaded: loaded)
        webView.navigationDelegate = navigation
        defer {
            webView.stopLoading()
            handler.resetPage()
            NativeAudioRemoteController.shared.revoke()
            player.stop()
            store.preferNativeAudioPlayer = preferred
            store.allowHomeAssistantPlaybackControl = remoteAllowed
            Current.cachedApis = previousCachedApis
            Current.servers = previousServers
            controller.removeScriptMessageHandler(forName: "nativeAudio", contentWorld: .page)
        }
        webView.loadHTMLString("<html></html>", baseURL: URL(string: "http://homeassistant.local:8123"))
        await fulfillment(of: [loaded], timeout: 15)

        handler.ensureRemoteControl(for: webView)
        XCTAssertNil(player.owner)
        XCTAssertTrue(connection.pendingSubscriptions.isEmpty)
        store.preferNativeAudioPlayer = true
        handler.ensureRemoteControl(for: webView)
        for _ in 0 ..< 200 where connection.pendingSubscriptions.isEmpty {
            try await Task.sleep(for: .milliseconds(10))
        }
        let subscription = try XCTUnwrap(connection.pendingSubscriptions.first {
            $0.request.type.command == "mobile_app/native_audio_channel"
        })
        let session = try XCTUnwrap(subscription.request.data["session_id"] as? String)
        subscription.handler(subscription.cancellable, .dictionary(["type": "ready", "channel_id": "channel"]))
        for _ in 0 ..< 200 where connection.pendingRequests.isEmpty {
            try await Task.sleep(for: .milliseconds(10))
        }
        let initialState = try XCTUnwrap(connection.pendingRequests.first {
            $0.request.type.command == "mobile_app/native_audio_state"
        })
        XCTAssertEqual(
            (initialState.request.data["state"] as? [String: Any])?["session_id"] as? String, session
        )
        initialState.completion(.success(.empty))

        let authorized = try await webView.callAsyncJavaScript(
            "return await window.companionAudio.request('remote/authorize');",
            arguments: [:], in: nil, contentWorld: .page
        ) as? [String: Any]
        XCTAssertEqual(authorized?["session_id"] as? String, session)
        _ = try await webView.callAsyncJavaScript(
            "return await window.companionAudio.request('remote/revoke');",
            arguments: [:], in: nil, contentWorld: .page
        )
        XCTAssertTrue(subscription.cancellable.wasCancelled)
    }

    func testSettingsChangesNotifyOnlyTheTrustedPage() async throws {
        let store = Current.settingsStore
        let preferred = store.preferNativeAudioPlayer
        let remoteAllowed = store.allowHomeAssistantPlaybackControl
        defer {
            store.preferNativeAudioPlayer = preferred
            store.allowHomeAssistantPlaybackControl = remoteAllowed
        }
        store.preferNativeAudioPlayer = false
        store.allowHomeAssistantPlaybackControl = true
        let sut = WebViewController(server: .fake())
        sut.setValue(UIView(), forKey: "view")
        let webView = WKWebView()
        sut.webView = webView
        let loaded = expectation(description: "Trusted settings page loaded")
        let navigation = Navigation(loaded: loaded)
        webView.navigationDelegate = navigation
        defer { webView.stopLoading() }
        webView.loadHTMLString(
            "<script>window.addEventListener('companion-native-audio-preference-change', e => window.preference = e.detail);</script>",
            baseURL: URL(string: "http://homeassistant.local:8123")
        )
        await fulfillment(of: [loaded], timeout: 15)

        sut.updateNativeAudioPreferenceForNotification()
        let first = try await webView.evaluateJavaScript("window.preference") as? [String: Bool]
        XCTAssertEqual(first?["preferNativePlayer"], false)
        XCTAssertEqual(first?["allowRemoteControl"], false)
        store.preferNativeAudioPlayer = true
        store.allowHomeAssistantPlaybackControl = false
        sut.updateNativeAudioPreferenceForNotification()
        let second = try await webView.evaluateJavaScript("window.preference") as? [String: Bool]
        XCTAssertEqual(second?["preferNativePlayer"], true)
        XCTAssertEqual(second?["allowRemoteControl"], false)

        let untrustedLoaded = expectation(description: "Untrusted settings page loaded")
        let untrustedNavigation = Navigation(loaded: untrustedLoaded)
        webView.navigationDelegate = untrustedNavigation
        webView.loadHTMLString(
            "<script>window.addEventListener('companion-native-audio-preference-change', e => window.preference = e.detail);</script>",
            baseURL: URL(string: "https://other.example")
        )
        await fulfillment(of: [untrustedLoaded], timeout: 15)
        sut.updateNativeAudioPreferenceForNotification()
        let wasNotNotified = try await webView.evaluateJavaScript("window.preference === undefined") as? Bool
        XCTAssertEqual(wasNotNotified, true)
    }
}
