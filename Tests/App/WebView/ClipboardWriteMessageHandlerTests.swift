@testable import HomeAssistant
import Shared
import SharedTesting
import Testing
import WebKit

@Suite(.isolatedEnvironment)
struct ClipboardWriteMessageHandlerTests {
    @Test func writesTextAndRepliesSuccessfullyForIngressFromConfiguredOrigin() {
        ServerFixture.reset()
        var writtenText: String?
        var replyError: String?
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { writtenText = $0 }
        )

        handler.handleMessage(
            body: ["text": "copied from Music Assistant"],
            requestURL: URL(string: "https://external.example.com/api/hassio_ingress/music_assistant")!,
            scheme: "https",
            host: "external.example.com",
            port: 443,
            replyHandler: { _, error in replyError = error }
        )

        #expect(writtenText == "copied from Music Assistant")
        #expect(replyError == nil)
    }

    @Test func rejectsOrdinaryFrontendURLWithoutWritingOrReplyingSuccess() {
        ServerFixture.reset()
        var didWrite = false
        var replyError: String?
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { _ in didWrite = true }
        )

        handler.handleMessage(
            body: ["text": "should not be copied"],
            requestURL: URL(string: "https://external.example.com/lovelace/music")!,
            scheme: "https",
            host: "external.example.com",
            port: 443,
            replyHandler: { _, error in replyError = error }
        )

        #expect(!didWrite)
        #expect(replyError == "Origin or path is not allowed to write to the clipboard")
    }

    @Test func rejectsIngressFromOriginOutsideConfiguredServerOrigins() {
        ServerFixture.reset()
        var didWrite = false
        var replyError: String?
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { _ in didWrite = true }
        )

        handler.handleMessage(
            body: ["text": "should not be copied"],
            requestURL: URL(string: "https://evil.example.com/api/hassio_ingress/music_assistant")!,
            scheme: "https",
            host: "evil.example.com",
            port: 443,
            replyHandler: { _, error in replyError = error }
        )

        #expect(!didWrite)
        #expect(replyError == "Origin or path is not allowed to write to the clipboard")
    }

    @Test func rejectsMalformedIngressMessageWithoutWriting() {
        ServerFixture.reset()
        var didWrite = false
        var replyError: String?
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { _ in didWrite = true }
        )

        handler.handleMessage(
            body: ["text": 123],
            requestURL: URL(string: "https://external.example.com/api/hassio_ingress/music_assistant")!,
            scheme: "https",
            host: "external.example.com",
            port: 443,
            replyHandler: { _, error in replyError = error }
        )

        #expect(!didWrite)
        #expect(replyError == "Malformed clipboard message")
    }

    /// A message from the web view itself carries its frame's address and origin; on the main thread the
    /// write happens in place.
    @Test @MainActor func writesTextSentFromAnIngressFrame() throws {
        ServerFixture.reset()
        var writtenText: String?
        var replies: [String?] = []
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { writtenText = $0 }
        )
        let origin = try #require(StubSecurityOrigin.make())
        let request = try URLRequest(url: #require(URL(
            string: "https://external.example.com/api/hassio_ingress/music_assistant"
        )))
        let message = FramedScriptMessage(
            body: ["text": "copied in place"],
            frameInfo: StubFrameInfo(isMainFrame: false, request: request, origin: origin)
        )

        handler.userContentController(WKUserContentController(), didReceive: message) { _, error in
            replies.append(error)
        }

        #expect(writtenText == "copied in place")
        #expect(replies == [nil])
    }

    @Test func rejectsAnIngressMessageThatIsNotAnObject() {
        ServerFixture.reset()
        var didWrite = false
        var replyError: String?
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { _ in didWrite = true }
        )

        handler.handleMessage(
            body: "just text",
            requestURL: URL(string: "https://external.example.com/api/hassio_ingress/music_assistant")!,
            scheme: "https",
            host: "external.example.com",
            port: 443,
            replyHandler: { _, error in replyError = error }
        )

        #expect(!didWrite)
        #expect(replyError == "Malformed clipboard message")
    }

    @Test @MainActor func userScriptOnlyInstallsClipboardShimForIngressDocuments() {
        Current.isCatalyst = false
        let script = ClipboardWriteMessageHandler.userScript

        #expect(script.injectionTime == .atDocumentStart)
        #expect(!script.isForMainFrameOnly)
        #expect(script.source.contains("window.location.pathname.startsWith(\"/api/hassio_ingress/\")"))
        #expect(script.source.contains("isPatchedMainFrame = false"))
        #expect(script.source.contains("text: String(text)"))
        #expect(script.source.contains("writable: true"))
    }

    // MARK: - Mac

    @Test(arguments: [
        (isCatalyst: true, isMainFrame: true, host: "external.example.com", writes: true),
        (isCatalyst: true, isMainFrame: false, host: "external.example.com", writes: false),
        (isCatalyst: true, isMainFrame: true, host: "evil.example.com", writes: false),
        (isCatalyst: false, isMainFrame: true, host: "external.example.com", writes: false),
    ])
    func writesFromTheFrontendOnlyInTheMainFrameOnTheMac(
        isCatalyst: Bool,
        isMainFrame: Bool,
        host: String,
        writes: Bool
    ) {
        ServerFixture.reset()
        Current.isCatalyst = isCatalyst
        var writtenText: String?
        var replyError: String?
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { writtenText = $0 }
        )

        handler.handleMessage(
            body: ["text": "long-lived token"],
            requestURL: URL(string: "https://\(host)/profile/security"),
            isMainFrame: isMainFrame,
            scheme: "https",
            host: host,
            port: 443,
            replyHandler: { _, error in replyError = error }
        )

        #expect(writtenText == (writes ? "long-lived token" : nil))
        #expect((replyError == nil) == writes)
    }

    @Test @MainActor func userScriptPatchesTheMainFrameOnTheMac() {
        Current.isCatalyst = true

        #expect(ClipboardWriteMessageHandler.userScript.source.contains("isPatchedMainFrame = true"))
    }

    /// A frontend message has to carry its frame through the WebKit entry point to be let through.
    @Test @MainActor func writesTextSentFromTheMainFrameOnTheMac() throws {
        ServerFixture.reset()
        Current.isCatalyst = true
        var writtenText: String?
        var replies: [String?] = []
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { writtenText = $0 }
        )
        let origin = try #require(StubSecurityOrigin.make())
        let request = try URLRequest(url: #require(URL(string: "https://external.example.com/profile/security")))
        let message = FramedScriptMessage(
            body: ["text": "long-lived token"],
            frameInfo: StubFrameInfo(isMainFrame: true, request: request, origin: origin)
        )

        handler.userContentController(WKUserContentController(), didReceive: message) { _, error in
            replies.append(error)
        }

        #expect(writtenText == "long-lived token")
        #expect(replies == [nil])
    }

    // MARK: - In a web view

    /// The page tries to write as it loads, with no click and while claiming there was one.
    /// `evaluateJavaScript` counts as a click, so what it runs afterwards may write.
    @Test @MainActor func aPageOnlyReachesTheClipboardDuringAClick() async throws {
        ServerFixture.reset()
        var written: [String] = []
        let handler = ClipboardWriteMessageHandler(
            server: ServerFixture.withRemoteConnection,
            writeToPasteboard: { written.append($0) }
        )
        let configuration = WKWebViewConfiguration()
        handler.install(in: configuration.userContentController)
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.loadHTMLString(
            """
            <script>
            Object.defineProperty(navigator, "userActivation", { value: { isActive: true } });
            const bridge = window.webkit?.messageHandlers?.clipboardWrite;
            bridge?.postMessage({ text: "posted directly" });
            window.outcome = "pending";
            navigator.clipboard.writeText("without a click").then(
                () => { window.outcome = "settled"; },
                () => { window.outcome = "settled"; }
            );
            </script>
            """,
            baseURL: URL(string: "https://external.example.com/api/hassio_ingress/music_assistant")
        )

        try await waitUntil("window.outcome === 'settled'", in: webView)
        #expect(written.isEmpty)

        _ = try await webView.evaluateJavaScript(
            """
            window.outcome = "pending";
            navigator.clipboard.writeText("copied \\"in\\" a click").then(() => { window.outcome = "copied"; });
            null
            """
        )
        try await waitUntil("window.outcome === 'copied'", in: webView)
        #expect(written == ["copied \"in\" a click"])
    }

    @MainActor private func waitUntil(_ condition: String, in webView: WKWebView) async throws {
        let deadline = Date().addingTimeInterval(30)
        while Date() < deadline {
            if try await webView.evaluateJavaScript(condition) as? Bool == true { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        Issue.record("Timed out waiting for \(condition)")
    }
}
