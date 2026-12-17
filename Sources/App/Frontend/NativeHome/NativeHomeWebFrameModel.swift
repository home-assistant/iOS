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
        let serverURL = await server.activeURL()
        switch source {
        case let .address(address):
            guard let url = NativeHomeWebSource.url(forAddress: address, serverURL: serverURL) else {
                phase = .failed(L10n.NativeHome.Web.Error.address, canRetry: false)
                return
            }
            webView.load(URLRequest(url: url))
        case let .addon(slug):
            let client = DashboardServerClient(server: server)
            guard let serverURL, let ingress = await client.addonIngress(slug: slug, session: ingressSession),
                  let url = URL(string: ingress.path, relativeTo: serverURL)?.absoluteURL else {
                phase = .failed(L10n.NativeHome.Web.Error.addon, canRetry: true)
                return
            }
            await setSession(ingress.session, for: serverURL)
            webView.load(URLRequest(url: url))
            keepSessionAlive(slug: slug, serverURL: serverURL)
        }
    }

    /// Stops what the page is doing, for when it leaves the screen.
    func stop() {
        keepAlive?.cancel()
        keepAlive = nil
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
        // The server's own certificate, client certificate and exceptions, as everywhere else.
        let result = server.info.connection.evaluate(challenge)
        completionHandler(result.0, result.1)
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
}
