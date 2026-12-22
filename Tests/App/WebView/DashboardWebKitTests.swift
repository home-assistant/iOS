@testable import Shared
@preconcurrency import WebKit
import XCTest

final class DashboardWebKitTests: XCTestCase {
    @MainActor
    func testDefaultDashboardUsesConfirmedConfigAndPreservesOrigin() async throws {
        try await checkDocument(path: "lovelace", result: "resolve({views:[{title:'Küche'}]})", expected: "Küche")
    }

    @MainActor
    func testHTTPSReturnsUpdatedConfigWithoutRedirect() async throws {
        try await checkDocument(
            path: "hidden-dashboard",
            result: "resolve({views:[{title:'Updated'}]})",
            expected: "Updated"
        )
    }

    @MainActor
    func testDeniedDashboardIsNotDelivered() async throws {
        try await checkDocument(path: "hidden-dashboard", result: "reject(Error('denied'))", expected: "denied")
    }

    @MainActor
    private func checkDocument(path: String, result: String, expected: String) async throws {
        let origin = "https://dashboard.invalid:8123"
        let url = try XCTUnwrap(URL(string: origin + "/?external_auth=1"))
        let cache = try XCTUnwrap(LocalDashboardCache(
            serverID: UUID().uuidString, login: "test", version: "1", url: url,
            internalURL: url, isOnHomeNetwork: true
        ))
        defer { cache.remove() }
        let response = try XCTUnwrap(HTTPURLResponse(
            url: url, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "text/html; charset=utf-8"]
        ))
        let html = """
        <!doctype html><html><head></head><body>
        <home-assistant></home-assistant><!-- /frontend_latest/ -->
        <script>
          let resolve, reject, delivered = false;
          const request = new Promise((ok, err) => {resolve = ok; reject = err;});
          window.hassConnection = Promise.resolve({conn: {sendMessagePromise: message =>
            message.url_path === \(path == "lovelace" ? "null" : "'hidden-dashboard'") ?
              request : Promise.reject(Error("wrong dashboard"))}});
          const read = window.llConfProm;
          window.llConfProm = undefined;
          read.then(v => v.views[0].title, e => e.message).then(value => {
            delivered = true;
            document.title = location.origin + "|" + value;
          });
          window.finishRequest = () => {
            if (delivered) { document.title = "premature"; return; }
            \(result);
          };
        document.title = "waiting";
        </script></body></html>
        """
        try cache.savePage(Data(html.utf8), response: response)
        try cache.saveConfiguration(#"{"path":"\#(path)","config":{"views":[{"title":"Küche"}]}}"#)
        let (body, reply) = try XCTUnwrap(cache.page())
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 844), configuration: configuration)
        defer { webView.stopLoading() }
        webView.loadSimulatedRequest(URLRequest(url: url), response: reply, responseData: body)
        // Let the page run the preload script before completing the server request.
        // A stalled WebContent process and a pending dashboard promise are different failures.
        let started = await LoadTolerantDeadline.waitUntil(seconds: 15) {
            webView.title == "waiting" && !webView.isLoading
        }
        guard started else {
            return XCTFail("WebKit did not start the test document (progress \(webView.estimatedProgress))")
        }
        XCTAssertEqual(webView.url, url)
        _ = try await webView.evaluateJavaScript("window.finishRequest(); true")
        let finished = await LoadTolerantDeadline.waitUntil(seconds: 15) { webView.title != "waiting" }
        guard finished else { return XCTFail("Dashboard promise did not settle after the server replied") }
        XCTAssertEqual(webView.title, origin + "|" + expected)
    }
}
