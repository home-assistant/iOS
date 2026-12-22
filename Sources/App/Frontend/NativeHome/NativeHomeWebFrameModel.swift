import Shared
import SwiftUI
import WebKit

/// Loads a page that stays a web page (a site the user framed, the interface of an add-on) in a
/// web view of its own, and says how that is going.
///
/// It is the one place the native home has a web view. It shows somebody else's page and nothing
/// of the frontend: the server's own pages are drawn natively or said to be missing.
@MainActor
final class NativeHomeWebFrameModel: NSObject, ObservableObject {
    enum Phase: Equatable {
        case loading
        case loaded
        /// What went wrong, in words, and whether trying again could go differently.
        case failed(String, canRetry: Bool)
    }

    @Published private(set) var phase: Phase = .loading

    let webView: WKWebView
    private let server: Server
    private let source: NativeHomeWebSource
    private let onOpenExternal: (URL) -> Void
    /// The session an add-on's interface is loaded under, kept alive while the page is shown.
    private var ingressSession: String?
    private var keepAlive: Task<Void, Never>?
    /// Counts the loads started and the times the page left the screen: a load that finds it
    /// changed after waiting on the server was overtaken, and stops there.
    private var loadGeneration = 0

    /// How often an add-on's session is asked about, which is what keeps it from running out:
    /// the frontend's own minute.
    static let sessionRefreshInterval: Duration = .seconds(60)
    /// The cookie the server reads an add-on's session from, and the path it is asked for under.
    static let sessionCookieName = "ingress_session"
    static let sessionCookiePath = "/api/hassio_ingress/"

    /// - Parameter onOpenExternal: a link the page opens in a window of its own, which goes to
    ///   the browser.
    init(server: Server, source: NativeHomeWebSource, onOpenExternal: @escaping (URL) -> Void) {
        self.server = server
        self.source = source
        self.onOpenExternal = onOpenExternal
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        // An add-on's copy buttons, as in the frontend's web view: on a plain-HTTP connection WebKit
        // gives its interface no clipboard of its own.
        configuration.userContentController.addScriptMessageHandler(
            ClipboardWriteMessageHandler(server: server),
            contentWorld: .page,
            name: ClipboardWriteMessageHandler.messageName
        )
        configuration.userContentController.addUserScript(ClipboardWriteMessageHandler.userScript)
        self.webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .clear
    }

    deinit {
        keepAlive?.cancel()
    }

    /// Loads the page, from the start.
    func load() async {
        phase = .loading
        keepAlive?.cancel()
        loadGeneration += 1
        let generation = loadGeneration
        let serverURL = await server.activeURL()
        guard isCurrent(generation) else {
            return
        }
        switch source {
        case let .address(address):
            guard let url = NativeHomeWebSource.url(forAddress: address, serverURL: serverURL) else {
                phase = .failed(L10n.NativeHome.Web.Error.address, canRetry: false)
                return
            }
            webView.load(URLRequest(url: url))
        case let .addon(slug):
            let client = DashboardServerClient(server: server)
            let ingress = await client.addonIngress(slug: slug, session: ingressSession)
            guard isCurrent(generation) else {
                return
            }
            guard let serverURL, let ingress,
                  let url = URL(string: ingress.path, relativeTo: serverURL)?.absoluteURL else {
                phase = .failed(L10n.NativeHome.Web.Error.addon, canRetry: true)
                return
            }
            await setSession(ingress.session, for: serverURL)
            // Off the screen meanwhile, the hidden page is not loaded and its session not kept up.
            guard isCurrent(generation) else {
                return
            }
            webView.load(URLRequest(url: url))
            keepSessionAlive(slug: slug, serverURL: serverURL)
        }
    }

    /// Stops what the page is doing, for when it leaves the screen, a load still waiting on the
    /// server included.
    func stop() {
        loadGeneration += 1
        keepAlive?.cancel()
        keepAlive = nil
    }

    /// Whether the load counted `generation` is still the one to finish.
    private func isCurrent(_ generation: Int) -> Bool {
        generation == loadGeneration && !Task.isCancelled
    }

    private func setSession(_ session: String, for serverURL: URL) async {
        ingressSession = session
        guard let cookie = Self.sessionCookie(session, for: serverURL) else {
            return
        }
        await webView.configuration.websiteDataStore.httpCookieStore.setCookie(cookie)
    }

    /// The cookie that carries an add-on's session, as the frontend sets it.
    static func sessionCookie(_ session: String, for serverURL: URL) -> HTTPCookie? {
        guard let host = serverURL.host else {
            return nil
        }
        var properties: [HTTPCookiePropertyKey: Any] = [
            .name: sessionCookieName,
            .value: session,
            .domain: host,
            .path: sessionCookiePath,
            .sameSitePolicy: HTTPCookieStringPolicy.sameSiteStrict.rawValue,
        ]
        if serverURL.scheme?.lowercased() == "https" {
            properties[.secure] = "TRUE"
        }
        return HTTPCookie(properties: properties)
    }

    private func keepSessionAlive(slug: String, serverURL: URL) {
        keepAlive = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.sessionRefreshInterval)
                guard !Task.isCancelled, let self else {
                    return
                }
                let client = DashboardServerClient(server: server)
                // Asked about, the session lives on; one that ran out is replaced.
                if let ingress = await client.addonIngress(slug: slug, session: ingressSession),
                   ingress.session != ingressSession {
                    await setSession(ingress.session, for: serverURL)
                }
            }
        }
    }
}

extension NativeHomeWebFrameModel: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        phase = .loaded
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        // Something of the page is there: what is left of loading goes on behind it.
        phase = .loaded
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        fail(with: error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        fail(with: error)
    }

    private func fail(with error: Error) {
        // A navigation that gave way to another one is not a page that could not be loaded.
        guard (error as? URLError)?.code != .cancelled, (error as NSError).code != NSURLErrorCancelled else {
            return
        }
        Current.Log.error("Native home: a web frame failed to load: \(error)")
        phase = .failed(error.localizedDescription, canRetry: true)
    }

    func webView(
        _ webView: WKWebView,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        let connection = server.info.connection
        // A framed site is somebody else's: the server's client certificate and the exceptions
        // made for its certificate are the server's alone.
        guard Self.isServer(challenge.protectionSpace, serverURLs: connection.configuredURLs) else {
            completionHandler(.performDefaultHandling, nil)
            return
        }
        // The server's own certificate, client certificate and exceptions, as everywhere else.
        let result = connection.evaluate(challenge)
        completionHandler(result.0, result.1)
    }

    /// Whether a challenge comes from one of the server's addresses: the same host and port.
    nonisolated static func isServer(_ protectionSpace: URLProtectionSpace, serverURLs: [URL]) -> Bool {
        let host = protectionSpace.host.lowercased()
        return serverURLs.contains { url in
            guard url.host?.lowercased() == host else {
                return false
            }
            let defaultPort = url.scheme?.lowercased() == "http" ? 80 : 443
            return (url.port ?? defaultPort) == protectionSpace.port
        }
    }
}

extension NativeHomeWebFrameModel: WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        // A link that asks for a window of its own gets the browser.
        if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
            onOpenExternal(url)
        }
        return nil
    }

    // The page's own dialogs, as the frontend's web view shows them: without these WebKit drops an
    // `alert()` and answers `confirm()` and `prompt()` with a cancel.

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        let completion = JavaScriptPanelCompletion<Void>(fallback: ()) { completionHandler() }
        present(
            Self.alert(message: message, completion: completion),
            over: webView,
            orElse: completion.callWithFallback
        )
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        let completion = JavaScriptPanelCompletion(fallback: false, handler: completionHandler)
        present(
            Self.confirm(message: message, completion: completion),
            over: webView,
            orElse: completion.callWithFallback
        )
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptTextInputPanelWithPrompt prompt: String,
        defaultText: String?,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (String?) -> Void
    ) {
        let completion = JavaScriptPanelCompletion<String?>(fallback: nil, handler: completionHandler)
        present(
            Self.prompt(prompt, defaultText: defaultText, completion: completion),
            over: webView,
            orElse: completion.callWithFallback
        )
    }

    static func alert(message: String, completion: JavaScriptPanelCompletion<Void>) -> UIAlertController {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: L10n.Alerts.Alert.ok, style: .default) { _ in completion(()) })
        return alert
    }

    static func confirm(message: String, completion: JavaScriptPanelCompletion<Bool>) -> UIAlertController {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: L10n.Alerts.Confirm.ok, style: .default) { _ in completion(true) })
        alert.addAction(UIAlertAction(title: L10n.Alerts.Confirm.cancel, style: .cancel) { _ in completion(false) })
        return alert
    }

    static func prompt(
        _ prompt: String,
        defaultText: String?,
        completion: JavaScriptPanelCompletion<String?>
    ) -> UIAlertController {
        let alert = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        alert.addTextField { $0.text = defaultText }
        alert.addAction(UIAlertAction(title: L10n.Alerts.Prompt.ok, style: .default) { [weak alert] _ in
            completion(alert?.textFields?.first?.text ?? defaultText)
        })
        alert.addAction(UIAlertAction(title: L10n.Alerts.Prompt.cancel, style: .cancel) { _ in completion(nil) })
        return alert
    }

    /// Presents a dialog from whatever is on top of the page's window. With nothing to present
    /// from, the page is answered as if it were dismissed.
    private func present(_ alert: UIAlertController, over webView: WKWebView, orElse fallback: () -> Void) {
        var presenter = webView.window?.rootViewController
        while let presented = presenter?.presentedViewController, !presented.isBeingDismissed {
            presenter = presented
        }
        guard let presenter else {
            fallback()
            return
        }
        presenter.present(alert, animated: true)
    }
}
