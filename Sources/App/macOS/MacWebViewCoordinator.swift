#if os(macOS)
import AppKit
import Shared
import WebKit

@MainActor
final class MacWebViewCoordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
    private static let frameLoadInterrupted = 102

    private let downloads = MacDownloads()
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

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction
    ) async -> WKNavigationActionPolicy {
        navigationAction.shouldPerformDownload ? .download : .allow
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationResponse: WKNavigationResponse
    ) async -> WKNavigationResponsePolicy {
        let response = navigationResponse.response
        return MacDownloads.isDownload(response, canShow: navigationResponse.canShowMIMEType) ? .download : .allow
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = downloads
    }

    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = downloads
    }

    /// The user's server may use the camera and microphone once macOS lets the app; any other page has to ask.
    func webView(
        _ webView: WKWebView,
        decideMediaCapturePermissionsFor origin: WKSecurityOrigin,
        initiatedBy frame: WKFrameInfo,
        type: WKMediaCaptureType
    ) async -> WKPermissionDecision {
        isShownServer(scheme: origin.protocol, host: origin.host, port: origin.port) ? .grant : .prompt
    }

    /// WebKit gives the port of an origin as 0 when it is the scheme's own.
    func isShownServer(scheme: String, host: String, port: Int) -> Bool {
        guard let shownURL, let shownScheme = shownURL.scheme?.lowercased() else { return false }
        func standard(_ port: Int?, _ scheme: String) -> Int {
            guard let port, port != 0 else { return scheme == "https" ? 443 : 80 }
            return port
        }
        return shownScheme == scheme.lowercased() && shownURL.host?.lowercased() == host.lowercased()
            && standard(shownURL.port, shownScheme) == standard(port, scheme.lowercased())
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Current.Log.info("The frontend finished loading")
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        Current.Log.error("The frontend failed to load: \(error.localizedDescription)")
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        // A page that turned out to be a file is downloaded instead.
        let error = error as NSError
        guard error.domain != "WebKitErrorDomain" || error.code != Self.frameLoadInterrupted else { return }
        Current.Log.error("The frontend could not be reached: \(error.localizedDescription)")
    }
}
#endif
