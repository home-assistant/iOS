#if os(macOS)
import AppKit
import OSLog
import WebKit

final class MacWebViewCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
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

    /// A link to a new window opens in the browser.
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url,
           ["http", "https"].contains(url.scheme?.lowercased()) {
            NSWorkspace.shared.open(url)
        }
        return nil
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
