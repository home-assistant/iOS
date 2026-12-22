import Foundation
import Shared
import WebKit

extension WebViewController {
    private static let dashboardReader: String? = {
        guard let url = Bundle.main.url(forResource: "OfflineDashboard", withExtension: "js") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }()

    // WebKit can start loading before the hosting controller gets its final bounds.
    // Re-check the actual window geometry after launch, rotation and split-view resizing.
    func updateDashboardViewport() {
        guard let size = webView?.bounds.size, size.width > 0, size.height > 0,
              size != dashboardViewport else { return }
        dashboardViewport = size
        guard Current.settingsStore.offlineDashboardEnabled, !isRetired else { return }
        if connectionState.isReadyForDisplay {
            scheduleDashboardCapture()
        } else if let url = overlayState?.dashboardRequestURL {
            restoreOfflineDashboard(for: url)
        }
    }

    // Wait for the first paint, then allow for lazy-loaded cards. No timers in the web page.
    @objc func scheduleDashboardCapture() {
        dashboardCaptureTask?.cancel()
        dashboardCaptureTask = nil
        guard Current.settingsStore.offlineDashboardEnabled, !Current.isCatalyst,
              !isRetired, !didLogOut, presentedPath == nil, connectionState.isReadyForDisplay else { return }
        dashboardCaptureTask = Task { [weak self] in
            var delay: UInt64 = 1
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: delay * 1_000_000_000)
                } catch {
                    return
                }
                guard let self, !Task.isCancelled else { return }
                await captureDashboard()
                delay = delay == 1 ? 4 : 30
            }
        }
    }

    func captureDashboard() async {
        guard let web = webView, let url = web.url,
              let store = offlineStore(for: url), let script = Self.dashboardReader else { return }
        let size = web.bounds.size
        func stillVisible() -> Bool {
            !Task.isCancelled && web === webView && web.url == url && !web.isLoading &&
                web.bounds.size == size && size.width > 0 && size.height > 0 &&
                connectionState.isReadyForDisplay && isFrontendOnScreen && onscreenEntityId == nil &&
                overlayState?.emptyState == nil && offlineStore(for: url) == store
        }
        guard stillVisible(),
              let json = try? await web.evaluateJavaScript(script) as? String,
              stillVisible(), json.utf8.count <= 65536,
              let payload = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any] else { return }

        // Snapshot only this dashboard, not the window, keyboard, native sheets or app controls.
        // Match the exact web view bounds, including CSS safe-area padding already applied by HA.
        let configuration = WKSnapshotConfiguration()
        configuration.rect = web.bounds
        configuration.afterScreenUpdates = true
        var preview: Data?
        if let image = try? await web.takeSnapshot(configuration: configuration) {
            guard stillVisible(),
                  let allowed = try? await web.callAsyncJavaScript(
                      "return " + script,
                      arguments: ["previewCheckOnly": true],
                      in: nil,
                      contentWorld: .page
                  ) as? Bool, allowed, stillVisible() else { return }
            preview = await Task.detached(priority: .utility) {
                image.jpegData(compressionQuality: 0.94)
            }.value
        }
        guard stillVisible() else { return }
        store.save(payload, preview: preview)
    }

    func offlineStore(for url: URL) -> OfflineDashboard.Store? {
        guard Current.settingsStore.offlineDashboardEnabled, !Current.isCatalyst,
              !isRetired, !didLogOut, presentedPath == nil, connectionState != .authInvalid,
              untrustedServerTrust == nil, clientCertificateIssue == nil else { return nil }
        var route = server.info.connection
        guard let active = route.evaluateActiveURL(), active.baseIsEqual(to: url) else { return nil }
        var allowedHTTP: URL?
        if url.scheme == "http" {
            let network = Current.connectivity.lastKnownNetworkState()
            if route.isOnInternalNetwork(using: network) {
                allowedHTTP = route.address(for: .internal)
            } else if Current.connectivity.simpleNetworkType() == .wifi, active.isLocal,
                      route.internalSSIDs?.isEmpty != false, route.internalHardwareAddresses?.isEmpty != false,
                      [route.address(for: .internal), route.address(for: .external)]
                      .contains(where: { $0?.baseIsEqual(to: active) == true }) {
                // A standalone build may have no Wi-Fi name entitlement. Respect configured home
                // networks and the normal connection policy. Never select another server here.
                allowedHTTP = active
            }
        }
        return OfflineDashboard.Store(
            serverID: server.identifier.rawValue,
            login: server.info.token.refreshToken,
            version: server.info.version.description,
            url: url,
            trustedInternalURL: allowedHTTP,
            landscape: (webView?.bounds.width ?? 0) > (webView?.bounds.height ?? 0)
        )
    }

    func saveOfflineDashboard(_ payload: [String: Any]) {
        guard connectionState.isReadyForDisplay, let url = webView?.url else { return }
        offlineStore(for: url)?.save(payload)
    }

    func restoreOfflineDashboard(for url: URL?) {
        guard let overlayState else { return }
        overlayState.resetDashboard()
        guard let url, let store = offlineStore(for: url) else { return }
        overlayState.dashboardRequestURL = url
        overlayState.offlineRead = Task { [weak self, weak overlayState] in
            guard let entry = await store.read(), !Task.isCancelled,
                  let self, let overlayState, self.overlayState === overlayState,
                  offlineStore(for: url) == store else { return }
            if let bytes = entry.preview {
                // Older installs may have a wide image in the original portrait slot.
                guard let image = UIImage(data: bytes), let size = webView?.bounds.size,
                      OfflineDashboardView.matches(image.size, viewport: size) else { return }
                overlayState.dashboardImage = image
            }
            overlayState.offlineDashboard = entry
        }
    }
}
