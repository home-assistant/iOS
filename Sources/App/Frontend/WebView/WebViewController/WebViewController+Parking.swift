import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif
import WebKit

// MARK: - Parking

extension WebViewController {
    /// Only the Mac has windows that leave the screen while their scene stays in the foreground.
    func observeWindowVisibility() {
        #if targetEnvironment(macCatalyst) || os(macOS)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateFrontendParking),
            name: Current.macBridge.windowVisibilityDidChangeNotification,
            object: nil
        )
        #endif
    }

    /// Whether the scene is active and the web view is in its window.
    var isFrontendOnScreen: Bool {
        isSceneActive(frontendWindowScene) && !webViewParking.isParked
    }

    /// Parks or unparks to match whether a window is visible now, not what a notification reports.
    @objc func updateFrontendParking() {
        guard let isAnyAppWindowVisible, !isRetired else { return }
        if isAnyAppWindowVisible() {
            unparkFrontend()
        } else {
            webViewParking.schedule { [weak self] in
                self?.parkFrontendIfOutOfSight()
            }
        }
    }

    /// Parks the web view if it is still in its view and no window is visible when the timer fires.
    func parkFrontendIfOutOfSight() {
        guard let isAnyAppWindowVisible, !isRetired, let webView, isViewLoaded, webView.superview === view,
              !isAnyAppWindowVisible(),
              webViewParking.park(webView) else { return }
        Current.Log.info("Parking the frontend of \(server.identifier.rawValue) while no window is visible")
        // From here on the frontend is treated as one in the background.
        handleSceneDidEnterBackground()
        // A showing empty state would keep reconnecting into the hidden window, so it waits as well.
        if overlayState?.emptyState != nil, emptyStateStyle(for: connectionState) == .disconnected,
           clientCertificateIssue == nil {
            hideEmptyState()
            isEmptyStateDeferredUntilActive = true
        }
    }

    func unparkFrontend() {
        webViewParking.cancelScheduled()
        guard webViewParking.isParked, let webView else { return }
        Current.Log.info("Unparking the frontend of \(server.identifier.rawValue)")
        if webViewParking.unpark(webView, into: view) {
            restoreWebViewLayout()
        }
        // A scene that is not active yet reports its own activation.
        if isSceneActive(frontendWindowScene) {
            handleSceneDidActivate()
        }
    }

    /// The constraints between the web view and its siblings were removed along with the web view.
    private func restoreWebViewLayout() {
        #if os(macOS)
        setupWebViewConstraints()
        #else
        if let statusBarView {
            setupWebViewConstraints(statusBarView: statusBarView)
        }
        if assistZoomAnchorView != nil {
            assistZoomAnchorView?.removeFromSuperview()
            assistZoomAnchorView = AssistZoomAnchorView.install(in: view, alignedTo: webView)
        }
        #endif
    }
}
