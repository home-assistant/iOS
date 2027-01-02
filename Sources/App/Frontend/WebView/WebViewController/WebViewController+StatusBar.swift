import Shared
import SwiftUI
@preconcurrency import WebKit
#if os(macOS)
import AppKit
#endif

// MARK: - Status Bar & Toolbar

extension WebViewController {
    #if os(iOS)
    func setupStatusBarView() -> UIView {
        let statusBarView = UIView()
        statusBarView.tag = 111
        self.statusBarView = statusBarView

        view.addSubview(statusBarView)
        statusBarView.translatesAutoresizingMaskIntoConstraints = false

        // Re-pinned to the top of the web view on iOS, once there is one; see `setupWebViewConstraints`.
        let bottomConstraint = statusBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        statusBarBottomConstraint = bottomConstraint

        NSLayoutConstraint.activate([
            statusBarView.topAnchor.constraint(equalTo: view.topAnchor),
            statusBarView.leftAnchor.constraint(equalTo: view.leftAnchor),
            statusBarView.rightAnchor.constraint(equalTo: view.rightAnchor),
            bottomConstraint,
        ])

        return statusBarView
    }
    #endif

    func openServer(_ server: Server) {
        // Not `activate(server:)`: like the server-cycling gestures, the status bar menu switches
        // in place without sending the user back to the Home Assistant root.
        Current.sceneManager.appCoordinator(for: view.window?.windowScene).done { coordinator in
            coordinator.open(server: server)
        }
    }

    @objc func customizeToolbar() {
        #if os(macOS)
        view.window?.toolbar?.runCustomizationPalette(nil)
        #elseif targetEnvironment(macCatalyst)
        view.window?.windowScene?.titlebar?.toolbar?.runCustomizationPalette(nil)
        #endif
    }

    @objc func openServerInSafari() {
        guard let url = currentPageURL else { return }
        URLOpener.shared.open(url, options: [:], completionHandler: nil)
    }

    /// Gesture counterpart of the macOS toolbar's "Open in Safari" action. Unlike the toolbar item, it
    /// honors the browser picked in General settings, which is only offered outside of macOS.
    func openInBrowser() {
        guard let url = currentPageURL else { return }
        openURLInBrowser(url, self)
    }

    var currentPageURL: URL? {
        guard let url = webView.url else { return nil }
        return Self.urlWithoutExternalAuth(url)
    }

    /// `url` without the `external_auth` query item, which only makes sense to the frontend running inside
    /// our webview. The other query items keep their `?` separator and their percent encoding, so a value
    /// such as `%2B` is not turned into a `+` that the frontend would read as a space. Non-private for tests.
    static func urlWithoutExternalAuth(_ url: URL) -> URL? {
        guard var urlComponents = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        urlComponents.percentEncodedQueryItems = urlComponents.percentEncodedQueryItems?.filter {
            $0.name.removingPercentEncoding != "external_auth"
        }
        if urlComponents.percentEncodedQueryItems?.isEmpty == true {
            urlComponents.percentEncodedQueryItems = nil
        }
        return urlComponents.url
    }

    @objc func showFindInteraction() {
        #if os(macOS)
        textFinder.performAction(.showFindInterface)
        #else
        // Present the find interaction UI
        if let findInteraction = webView.findInteraction {
            findInteraction.presentFindNavigator(showingReplace: false)
        }
        #endif
    }
}

#if os(macOS)
extension WebViewController: NSUserInterfaceValidations {
    func validateUserInterfaceItem(_ item: NSValidatedUserInterfaceItem) -> Bool {
        guard item.action == #selector(performTextFinderAction(_:)) else { return true }
        guard let action = NSTextFinder.Action(rawValue: item.tag) else { return false }
        return textFinder.validateAction(action)
    }
}
#endif
