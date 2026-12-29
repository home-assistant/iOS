import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import WebKit

/// The web view a page that stays a web page is loaded in: what it hands the server's credentials
/// to, what it adds to the page, the page's dialogs, and a load the page left behind.
///
/// `.isolatedEnvironment`: the tests that load an add-on install a stub server in their own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeWebFrameModelTests {
    private func model(_ source: NativeHomeWebSource = .address("https://grafana.example")) -> NativeHomeWebFrameModel {
        NativeHomeWebFrameModel(server: ServerFixture.standard, source: source, onOpenExternal: { _ in })
    }

    @Test(arguments: [
        ("ha.example", 443, true),
        ("HA.example", 443, true),
        ("homeassistant.invalid", 8123, true),
        ("homeassistant.invalid", 8080, false),
        ("grafana.example", 443, false),
    ])
    func onlyTheServerIsHandedItsCredentials(host: String, port: Int, isServer: Bool) throws {
        let serverURLs = try [
            #require(URL(string: "https://ha.example")),
            #require(URL(string: "http://homeassistant.invalid:8123")),
        ]
        let space = URLProtectionSpace(
            host: host,
            port: port,
            protocol: "https",
            realm: nil,
            authenticationMethod: NSURLAuthenticationMethodClientCertificate
        )
        #expect(NativeHomeWebFrameModel.isServer(space, serverURLs: serverURLs) == isServer)
    }

    @Test func anAddOnsCopyButtonsReachTheClipboard() {
        let scripts = model().webView.configuration.userContentController.userScripts
        #expect(scripts.contains { $0.source == ClipboardWriteMessageHandler.userScript.source })
    }

    @Test func thePagesDialogsAskAsTheFrontendsDo() {
        var confirmed: [Bool] = []
        let confirm = NativeHomeWebFrameModel.confirm(
            message: "Delete?",
            completion: JavaScriptPanelCompletion(fallback: false) { confirmed.append($0) }
        )
        #expect(confirm.message == "Delete?")
        #expect(confirm.actions.map(\.title) == [L10n.Alerts.Confirm.ok, L10n.Alerts.Confirm.cancel])
        #expect(confirm.actions.map(\.style) == [.default, .cancel])

        let prompt = NativeHomeWebFrameModel.prompt(
            "Name?",
            defaultText: "Kitchen",
            completion: JavaScriptPanelCompletion<String?>(fallback: nil) { _ in }
        )
        #expect(prompt.textFields?.first?.text == "Kitchen")
        #expect(prompt.actions.map(\.title) == [L10n.Alerts.Prompt.ok, L10n.Alerts.Prompt.cancel])

        let alert = NativeHomeWebFrameModel.alert(
            message: "Saved",
            completion: JavaScriptPanelCompletion<Void>(fallback: ()) {}
        )
        #expect(alert.actions.map(\.title) == [L10n.Alerts.Alert.ok])
    }

    /// The page left the screen while its load waited on the server: nothing is loaded behind it.
    @Test func aLoadThePageLeftBehindStops() async {
        let model = model()
        let load = Task { await model.load() }
        // The load is waiting on the server's address when the page goes.
        await Task.yield()
        model.stop()
        await load.value
        #expect(model.webView.url == nil)

        // Back on screen, the page loads.
        await model.load()
        #expect(model.webView.url?.host == "grafana.example")
        model.stop()
    }

    @Test func anAddressThatIsNoPageFailsForGood() async {
        let model = model(.address("javascript:alert(1)"))

        await model.load()

        #expect(model.phase == .failed(L10n.NativeHome.Web.Error.address, canRetry: false))
        #expect(model.webView.url == nil)
    }

    @Test func anAddOnIsLoadedUnderItsSession() async throws {
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "supervisor/ingress/info": HAData(value: ["ingress_url": "/api/hassio_ingress/abc/"])
            case "supervisor/ingress/session": HAData(value: ["session": "s1"])
            default: nil
            }
        }
        let model = NativeHomeWebFrameModel(
            server: stub.server,
            source: .addon(slug: "grafana"),
            onOpenExternal: { _ in }
        )
        defer { model.stop() }

        await model.load()

        #expect(model.phase == .loading)
        #expect(model.webView.url?.absoluteString == "http://homeassistant.invalid:8123/api/hassio_ingress/abc/")
        // A new session was asked for: the one its cookie carries (see the session cookie test).
        #expect(stub.sent("supervisor/ingress/session").count == 1)
        #expect(stub.sent("supervisor/ingress/validate_session").isEmpty)
    }

    @Test func anAddOnTheServerWillNotOpenFailsAndCanBeTriedAgain() async {
        let stub = NativeHomeStubServer.install { _ in nil }
        let model = NativeHomeWebFrameModel(
            server: stub.server,
            source: .addon(slug: "grafana"),
            onOpenExternal: { _ in }
        )

        await model.load()

        #expect(model.phase == .failed(L10n.NativeHome.Web.Error.addon, canRetry: true))
    }

    @Test func aLoadOvertakenWhileTheAddOnWasAskedForStops() async {
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "supervisor/ingress/info": HAData(value: ["ingress_url": "/api/hassio_ingress/abc/"])
            case "supervisor/ingress/session": HAData(value: ["session": "s1"])
            default: nil
            }
        }
        let model = NativeHomeWebFrameModel(
            server: stub.server,
            source: .addon(slug: "grafana"),
            onOpenExternal: { _ in }
        )
        let load = Task { await model.load() }
        await Task.yield()
        model.stop()
        await load.value

        #expect(model.webView.url == nil)
    }

    @Test func theSessionCookieIsTheServersAndSecureOverHTTPS() throws {
        let https = try #require(URL(string: "https://ha.example"))
        let http = try #require(URL(string: "http://ha.local:8123"))
        let file = try #require(URL(string: "file:///tmp"))

        let secure = try #require(NativeHomeWebFrameModel.sessionCookie("s", for: https))
        #expect(secure.domain == "ha.example")
        #expect(secure.isSecure)
        let plain = try #require(NativeHomeWebFrameModel.sessionCookie("s", for: http))
        #expect(!plain.isSecure)
        #expect(NativeHomeWebFrameModel.sessionCookie("s", for: file) == nil)
    }

    @Test func thePhaseFollowsTheNavigation() {
        let model = model()

        model.webView(model.webView, didCommit: nil)
        #expect(model.phase == .loaded)

        model.webView(model.webView, didFailProvisionalNavigation: nil, withError: URLError(.cancelled))
        #expect(model.phase == .loaded)

        model.webView(model.webView, didFailProvisionalNavigation: nil, withError: URLError(.notConnectedToInternet))
        #expect(model.phase == .failed(URLError(.notConnectedToInternet).localizedDescription, canRetry: true))

        model.webView(model.webView, didFinish: nil)
        #expect(model.phase == .loaded)

        model.webView(model.webView, didFail: nil, withError: URLError(.timedOut))
        #expect(model.phase == .failed(URLError(.timedOut).localizedDescription, canRetry: true))
    }

    @Test func aChallengeFromAnotherSiteIsLeftToTheSystem() async {
        let model = model()
        let challenge = Self.challenge(host: "grafana.example", port: 443)

        let disposition = await withCheckedContinuation { continuation in
            model.webView(model.webView, didReceive: challenge) { disposition, _ in
                continuation.resume(returning: disposition)
            }
        }

        #expect(disposition == .performDefaultHandling)
    }

    @Test func aChallengeFromTheServerIsAnsweredAsTheServers() async {
        let stub = NativeHomeStubServer.install { _ in nil }
        let model = NativeHomeWebFrameModel(
            server: stub.server,
            source: .address("/local/a.html"),
            onOpenExternal: { _ in }
        )
        let challenge = Self.challenge(host: "homeassistant.invalid", port: 8123)
        let expected = stub.server.info.connection.evaluate(challenge)

        let disposition = await withCheckedContinuation { continuation in
            model.webView(model.webView, didReceive: challenge) { disposition, _ in
                continuation.resume(returning: disposition)
            }
        }

        #expect(disposition == expected.0)
    }

    @Test func aLinkForAWindowOfItsOwnGoesToTheBrowser() throws {
        var opened: [URL] = []
        let model = NativeHomeWebFrameModel(
            server: ServerFixture.standard,
            source: .address("https://grafana.example"),
            onOpenExternal: { opened.append($0) }
        )
        let url = try #require(URL(string: "https://example.com/docs"))

        let created = model.webView(
            model.webView,
            createWebViewWith: WKWebViewConfiguration(),
            for: NewWindowAction(url: url),
            windowFeatures: WKWindowFeatures()
        )

        #expect(created == nil)
        #expect(opened == [url])
    }

    @Test func thePagesDialogsAreAnsweredAsDismissedWithNothingToShowThemOver() async {
        let model = model()
        var alerted = false
        model.webView(model.webView, runJavaScriptAlertPanelWithMessage: "Hi", initiatedByFrame: Self.frame) {
            alerted = true
        }
        var confirmed: Bool?
        model.webView(model.webView, runJavaScriptConfirmPanelWithMessage: "Sure?", initiatedByFrame: Self.frame) {
            confirmed = $0
        }
        var prompted: String?? = .none
        model.webView(
            model.webView,
            runJavaScriptTextInputPanelWithPrompt: "Name?",
            defaultText: "Kitchen",
            initiatedByFrame: Self.frame
        ) { prompted = .some($0) }

        #expect(alerted)
        #expect(confirmed == false)
        #expect(prompted == .some(nil))
    }

    @Test func thePagesDialogsAreShownOverItsWindow() async throws {
        let model = model()
        let controller = UIViewController()
        controller.view.addSubview(model.webView)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            controller.dismiss(animated: false)
            window.isHidden = true
            window.rootViewController = nil
        }

        var confirmed: Bool?
        model.webView(model.webView, runJavaScriptConfirmPanelWithMessage: "Sure?", initiatedByFrame: Self.frame) {
            confirmed = $0
        }
        for _ in 0 ..< 100 where controller.presentedViewController == nil {
            try await Task.sleep(for: .milliseconds(20))
        }
        let alert = try #require(controller.presentedViewController as? UIAlertController)
        #expect(alert.message == "Sure?")
        #expect(confirmed == nil)

        model.webView(model.webView, runJavaScriptAlertPanelWithMessage: "Hi", initiatedByFrame: Self.frame) {}
        model.webView(
            model.webView,
            runJavaScriptTextInputPanelWithPrompt: "Name?",
            defaultText: nil,
            initiatedByFrame: Self.frame
        ) { _ in }
    }

    /// The frame a dialog comes from. WebKit's own frames are its to make: one made here crashes
    /// when it goes, so it never does.
    private static let frame = WKFrameInfo()

    private static func challenge(host: String, port: Int) -> URLAuthenticationChallenge {
        URLAuthenticationChallenge(
            protectionSpace: URLProtectionSpace(
                host: host,
                port: port,
                protocol: "https",
                realm: nil,
                authenticationMethod: NSURLAuthenticationMethodClientCertificate
            ),
            proposedCredential: nil,
            previousFailureCount: 0,
            failureResponse: nil,
            error: nil,
            sender: ChallengeSender()
        )
    }

    /// A link that asks for a window of its own: it targets no frame.
    private final class NewWindowAction: WKNavigationAction {
        private let url: URL

        init(url: URL) {
            self.url = url
            super.init()
        }

        override var request: URLRequest {
            URLRequest(url: url)
        }

        override var targetFrame: WKFrameInfo? {
            nil
        }
    }

    private final class ChallengeSender: NSObject, URLAuthenticationChallengeSender {
        func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge) {}
        func continueWithoutCredential(for challenge: URLAuthenticationChallenge) {}
        func cancel(_ challenge: URLAuthenticationChallenge) {}
    }
}
