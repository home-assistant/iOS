#if os(macOS)
import Shared
import SwiftUI
import WebKit

/// The frontend in a web view, set up as the iOS app's `WebViewController` sets up its own. The user
/// logs in on the page, and the web view keeps the login.
struct MacWebView: NSViewRepresentable {
    let url: URL
    /// Reloads the page each time it changes.
    let reloadRequests: Int

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.mediaTypesRequiringUserActionForPlayback = .audio
        configuration.defaultWebpagePreferences.preferredContentMode = .desktop

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        #if DEBUG
        webView.isInspectable = true
        #endif
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.show(url, reloadRequests: reloadRequests, in: webView)
    }

    func makeCoordinator() -> MacWebViewCoordinator {
        MacWebViewCoordinator()
    }
}

#Preview {
    MacWebView(url: AppConstants.WebURLs.homeAssistant, reloadRequests: 0)
}
#endif
