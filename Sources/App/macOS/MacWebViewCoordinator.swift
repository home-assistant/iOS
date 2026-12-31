#if os(macOS)
import OSLog
import WebKit

final class MacWebViewCoordinator: NSObject, WKNavigationDelegate {
    private static let log = Logger(subsystem: "io.home-assistant.mac", category: "WebView")

    private var shownURL: URL?
    private var reloadRequests = 0

    func show(_ url: URL, reloadRequests: Int, in webView: WKWebView) {
        if url != shownURL {
            shownURL = url
            webView.load(URLRequest(url: url))
        } else if reloadRequests != self.reloadRequests {
            webView.reload()
        }
        self.reloadRequests = reloadRequests
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Self.log.info("The frontend finished loading")
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        Self.log.error("The frontend failed to load: \(error.localizedDescription)")
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        Self.log.error("The frontend could not be reached: \(error.localizedDescription)")
    }
}
#endif
