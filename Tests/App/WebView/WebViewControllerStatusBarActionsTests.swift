@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit
import WebKit

/// The Mac title bar's actions on the web view: the page URL it hands to Safari, without the auth
/// parameter.
@Suite(.sharedState)
@MainActor
struct WebViewControllerStatusBarActionsTests {
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    private func makeSUT() -> WebViewController {
        let sut = WebViewController(server: .loopback())
        sut.isSceneActive = { _ in true }
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 640))
        // KVC-setting the view bypasses loadView/viewDidLoad, so nothing loads the server's URL.
        sut.setValue(containerView, forKey: "view")
        sut.webView = WKWebView(frame: containerView.bounds)
        sut.isAppInBackground = { false }
        return sut
    }

    private func load(_ html: String, baseURL: String, into sut: WebViewController) async throws {
        try sut.webView.loadHTMLString(html, baseURL: #require(URL(string: baseURL)))
        let expectation1 = await waitUntil { !sut.webView.isLoading && sut.webView.url != nil }
        #expect(expectation1)
    }

    private func withMockOpener(_ body: (MockURLOpener) async throws -> Void) async rethrows {
        let previous = URLOpener.shared
        let opener = MockURLOpener()
        URLOpener.shared = opener
        defer { URLOpener.shared = previous }
        try await body(opener)
    }

    @Test func thePageOpensInSafariWithoutItsAuthParameter() async throws {
        try await withMockOpener { opener in
            let sut = makeSUT()
            #expect(sut.currentPageURL == nil)
            sut.openServerInSafari()
            #expect(opener.openedURLs.isEmpty)

            try await load(
                "<html><body>Page</body></html>",
                baseURL: "https://ha.example.com/lovelace/0?external_auth=1",
                into: sut
            )
            #expect(sut.currentPageURL?.absoluteString == "https://ha.example.com/lovelace/0")

            sut.openServerInSafari()
            sut.openInBrowser()
            sut.customizeToolbar()
            sut.showFindInteraction()
            #expect(opener.openedURLs.first?.url.absoluteString == "https://ha.example.com/lovelace/0")
        }
    }

    @Test func aPageKeepsItsOtherQueryParameters() async throws {
        let sut = makeSUT()
        try await load("<html></html>", baseURL: "https://ha.example.com/map?external_auth=1&zoom=3", into: sut)
        #expect(sut.currentPageURL?.absoluteString == "https://ha.example.com/map?zoom=3")
    }
}
