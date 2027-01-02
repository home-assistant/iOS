import Shared
import SwiftUI

/// Hosts the `WebViewController` as a SwiftUI view. A server switch or SwiftUI identity reset builds a
/// fresh controller and discards the previous one.
struct FrontendView {
    let server: Server
    var initialPath: String?
    var onWebViewController: ((WebViewController) -> Void)?
    var onWebViewLoaded: ((WebViewController) -> Void)?
    var resetFrontendAction: (() -> Void)?
    var reconnectManager: WebViewReconnectManager?
    let overlayState: WebFrontendOverlayState

    init(
        server: Server,
        initialPath: String? = nil,
        onWebViewController: ((WebViewController) -> Void)? = nil,
        onWebViewLoaded: ((WebViewController) -> Void)? = nil,
        resetFrontendAction: (() -> Void)? = nil,
        reconnectManager: WebViewReconnectManager? = nil,
        overlayState: WebFrontendOverlayState
    ) {
        self.server = server
        self.initialPath = initialPath
        self.onWebViewController = onWebViewController
        self.onWebViewLoaded = onWebViewLoaded
        self.resetFrontendAction = resetFrontendAction
        self.reconnectManager = reconnectManager
        self.overlayState = overlayState
    }

    /// Non-private for tests.
    func makeWebViewController() -> WebViewController {
        let controller = WebViewController(server: server)
        controller.initialURLPath = initialPath
        controller.overlayState = overlayState
        controller.resetFrontendAction = resetFrontendAction
        controller.reconnectManager = reconnectManager
        controller.onWebViewLoaded = onWebViewLoaded
        return controller
    }
}

#if os(macOS)
extension FrontendView: NSViewControllerRepresentable {
    func makeNSViewController(context: Context) -> WebViewController {
        let webViewController = makeWebViewController()
        onWebViewController?(webViewController)
        return webViewController
    }

    func updateNSViewController(_ webViewController: WebViewController, context: Context) {
        // No-op: a server change recreates this view (keyed by server in `ContainerView`), never updates it.
    }

    /// SwiftUI is done with the controller; whatever else still holds it, its frontend must not run on.
    static func dismantleNSViewController(_ webViewController: WebViewController, coordinator: ()) {
        webViewController.retireFrontend()
    }
}
#else
extension FrontendView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> WebViewController {
        let webViewController = makeWebViewController()
        onWebViewController?(webViewController)
        return webViewController
    }

    func updateUIViewController(_ webViewController: WebViewController, context: Context) {
        // No-op: a server change recreates this view (keyed by server in `ContainerView`), never updates it.
    }

    /// SwiftUI is done with the controller; whatever else still holds it, its frontend must not run on.
    static func dismantleUIViewController(_ webViewController: WebViewController, coordinator: ()) {
        webViewController.retireFrontend()
    }
}
#endif
