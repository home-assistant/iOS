import Combine
import Shared
import UIKit
@preconcurrency import WebKit

extension WebViewController {
    @objc func discardLocalDashboard() {
        dashboardPrefetch?.task.cancel()
        dashboardPrefetch = nil
        dashboardDecode?.cancel()
        dashboardPreviewObserver = nil
        dashboardCapture?.cancel()
        dashboardFallback?.cancel()
        if dashboardCache != nil { Current.Log.verbose("Local dashboard: clearing active entry") }
        dashboardCache = nil
        overlayState?.dashboardPreview = nil
        dashboardImageView?.removeFromSuperview()
    }

    /// Decode from disk while WebKit is starting up. Do not navigate or show anything
    /// until the normal routing check confirms the same server, login and URL.
    func prefetchDashboardPreview() {
        guard Current.settingsStore.localDashboardEnabled, !Current.isCatalyst,
              !didLogOut, !isRetired, !isAppInBackground() else { return }
        var route = server.info.connection
        guard let base = route.evaluateActiveURL(),
              var components = URLComponents(url: base, resolvingAgainstBaseURL: true) else { return }
        components.queryItems = [URLQueryItem(name: "external_auth", value: "1")]
        guard let url = components.url, let cache = dashboardStore(for: url), cache.allowsFrontend else { return }
        dashboardPrefetch = (cache, Self.decodePreview(cache))
    }

    private static func decodePreview(_ cache: LocalDashboardCache) -> Task<(UIImage, Date)?, Never> {
        Task.detached(priority: .userInitiated) {
            guard !Task.isCancelled, let (bytes, date) = cache.preview(),
                  let image = UIImage(data: bytes), !Task.isCancelled else { return nil }
            return (image.preparingForDisplay() ?? image, date)
        }
    }

    /// Called only after the normal network and certificate policy has selected a server URL.
    func startDashboard(_ request: URLRequest) async {
        let prefetched = dashboardPrefetch
        dashboardPrefetch = nil
        discardLocalDashboard()
        guard !Current.isCatalyst, Current.settingsStore.localDashboardEnabled,
              let url = request.url, let cache = dashboardStore(for: url), cache.allowsFrontend else {
            load(request: request)
            return
        }
        dashboardCache = cache
        // Do not serialize WebKit startup behind the much larger JPEG read and decode.
        dashboardDecode = Task { [weak self] in
            let decoder = prefetched?.cache == cache ? prefetched?.task : nil
            let result = await (decoder ?? Self.decodePreview(cache)).value
            guard let (image, date) = result, !Task.isCancelled, let self,
                  dashboardCache == cache, dashboardStore(for: url) == cache,
                  !didLogOut, !isRetired, !isAppInBackground(), connectionState != .loaded,
                  connectionState != .authInvalid, Current.settingsStore.localDashboardEnabled,
                  let overlayState else { return }
            showDashboardPreview(image, date: date, state: overlayState)
        }
        let page = await Task.detached(priority: .userInitiated) { cache.page() }.value
        guard !Task.isCancelled, !isRetired, !didLogOut, !isAppInBackground() else { return }
        guard connectionState != .authInvalid, untrustedServerTrust == nil,
              clientCertificateIssue == nil else { return }
        guard dashboardCache == cache, Current.settingsStore.localDashboardEnabled,
              dashboardStore(for: url) == cache else {
            guard dashboardCache == nil || dashboardCache == cache else { return }
            discardLocalDashboard()
            guard let active = await server.webviewURL(), active.baseIsEqual(to: url),
                  !Task.isCancelled, !isRetired, !didLogOut, !isAppInBackground(),
                  dashboardCache == nil else { return }
            load(request: request)
            return
        }
        Current.Log.info("Local dashboard: page=\(page != nil), allowed=\(cache.allowsFrontend)")
        guard let (data, response) = page else {
            load(request: request)
            return
        }

        // Preserve the original origin, response security headers and the normal WebKit subresource cache.
        webView.loadSimulatedRequest(request, response: response, responseData: data)
        dashboardFallback = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self, !isRetired, !didLogOut, !isAppInBackground(),
                  connectionState != .loaded, connectionState != .authInvalid,
                  webView.url?.baseIsEqual(to: url) == true, dashboardCache == cache,
                  untrustedServerTrust == nil, clientCertificateIssue == nil else { return }
            cache.removePage()
            guard let active = await server.webviewURL(), active.baseIsEqual(to: url),
                  !Task.isCancelled, !isRetired, !didLogOut, !isAppInBackground(),
                  dashboardCache == cache, webView.url?.baseIsEqual(to: url) == true else { return }
            load(request: request)
        }
    }

    /// The snapshot represents the WKWebView bounds, not the safe area of the standby sheet.
    /// Pin all four edges to the source view so rotation and status bar changes move both together.
    private func showDashboardPreview(_ image: UIImage, date: Date, state: WebFrontendOverlayState) {
        guard let parent = webView.superview else { return }
        let cover = UIImageView()
        cover.translatesAutoresizingMaskIntoConstraints = false
        cover.backgroundColor = .systemGroupedBackground
        cover.contentMode = .scaleAspectFit
        cover.clipsToBounds = true
        cover.isUserInteractionEnabled = true
        cover.accessibilityElementsHidden = true
        parent.insertSubview(cover, aboveSubview: webView)
        NSLayoutConstraint.activate([
            cover.leadingAnchor.constraint(equalTo: webView.leadingAnchor),
            cover.trailingAnchor.constraint(equalTo: webView.trailingAnchor),
            cover.topAnchor.constraint(equalTo: webView.topAnchor),
            cover.bottomAnchor.constraint(equalTo: webView.bottomAnchor),
        ])
        cover.image = image
        dashboardImageView = cover
        state.dashboardPreview = (image, date)
        dashboardPreviewObserver = state.$dashboardPreview.sink { [weak cover] value in
            if value == nil { cover?.removeFromSuperview() }
        }
        Current.Log.info("Local dashboard: preview ready")
    }

    func dashboardStore(for url: URL) -> LocalDashboardCache? {
        // The active-URL lookup already refreshed network information before startDashboard.
        let connection = server.info.connection
        var home = url.scheme == "http" && connection.isOnInternalNetwork(
            using: Current.connectivity.lastKnownNetworkState()
        )
        var internalURL = connection.address(for: .internal)
        #if targetEnvironment(simulator)
        var route = connection
        // The simulator supplies no SSID. Only use the LAN address already selected by
        // the normal connection policy, and only if it is configured for this server.
        if url.scheme == "http", url.isLocal, Current.connectivity.lastKnownNetworkState().ssid == nil,
           let active = route.evaluateActiveURL(), active.baseIsEqual(to: url),
           [internalURL, connection.address(for: .external)].contains(where: { $0?.baseIsEqual(to: url) == true }) {
            internalURL = active
            home = true
        }
        #endif
        return LocalDashboardCache(
            serverID: server.identifier.rawValue,
            login: server.info.token.refreshToken,
            version: server.info.version.description,
            url: url,
            internalURL: internalURL,
            isOnHomeNetwork: home
        )
    }

    func dashboardDidConnect() {
        // A connected socket can precede the first rendered card by seconds.
        // Leave the preview mounted through the loader's hand-off to the live view.
        guard connectionState == .loaded || server.info.version < .frontendLoadedExternalBus else { return }
        dashboardDecode?.cancel()
        dashboardFallback?.cancel()
        guard let cache = dashboardCache, Current.settingsStore.localDashboardEnabled else { return }
        dashboardCapture?.cancel()
        Current.Log.verbose("Local dashboard: scheduling capture")
        dashboardCapture = Task { [weak self] in
            let needsFill = await Task.detached(priority: .utility) {
                cache.removeExpiredEntries()
                return !cache.hasPage
            }.value
            guard !Task.isCancelled else { return }
            if cache.allowsFrontend, needsFill {
                await self?.fillDashboardPage(cache)
            }
            // Let custom cards settle. Update only the originally opened view, never follow the user
            // into a settings panel, a different dashboard, or a more-info dialog.
            try? await Task.sleep(for: .seconds(2))
            var firstURL: URL?
            var retries = 2
            while !Task.isCancelled, self?.dashboardCache == cache {
                if let current = self?.webView.url {
                    if firstURL == nil { firstURL = current }
                    guard firstURL == current else { return }
                    let saved = await self?.captureDashboard(cache, current: current)
                    if saved == false, retries > 0 {
                        retries -= 1
                        try? await Task.sleep(for: .seconds(3))
                        continue
                    }
                    retries = 0
                }
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }

    // Fetch the public document without WebKit cookies, credentials or trust overrides.
    private func fillDashboardPage(_ cache: LocalDashboardCache) async {
        guard await canUpdateDashboard(cache) else { return }
        let config = URLSessionConfiguration.ephemeral
        config.urlCache = nil
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.httpCookieStorage = nil
        config.urlCredentialStorage = nil
        config.timeoutIntervalForResource = 6
        let session = URLSession(configuration: config, delegate: DashboardPageDelegate(), delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        if let (data, response) = try? await session.data(from: cache.url),
           let response = response as? HTTPURLResponse, !Task.isCancelled,
           await canUpdateDashboard(cache) {
            do {
                try await Task.detached(priority: .utility) {
                    try cache.savePage(data, response: response)
                }.value
            } catch {
                Current.Log.error("Local dashboard: HTML write failed")
            }
        }
    }

    private func canUpdateDashboard(_ cache: LocalDashboardCache) async -> Bool {
        if cache.url.scheme == "http", cache.allowsFrontend {
            await Current.connectivity.refreshNetworkInformation()
        }
        return !Task.isCancelled && !isRetired && !didLogOut && !isAppInBackground() && dashboardCache == cache &&
            Current.settingsStore.localDashboardEnabled && dashboardStore(for: cache.url) == cache
    }

    private func captureDashboard(_ cache: LocalDashboardCache, current: URL) async -> Bool {
        guard isFrontendOnScreen, connectionState.isReadyForDisplay, !isRetired, !didLogOut,
              current.baseIsEqual(to: cache.url), cache.url.path.count <= 1 || current.path == cache.url.path,
              onscreenEntityId == nil, webView.bounds.width > 0 else {
            Current.Log.verbose(
                "Local dashboard: skipped capture active=\(isFrontendOnScreen) ready=\(connectionState.isReadyForDisplay) " +
                    "dialog=\(onscreenEntityId != nil) layout=\(webView.bounds.width > 0)"
            )
            return false
        }
        let probe = """
        (() => {
          let node = document.querySelector("home-assistant");
          if (!node?.hass?.connection?.connected || node.hass.editMode || location.hash ||
              document.visibilityState !== "visible" || document.querySelector("dialog[open]") ||
              node.shadowRoot?.querySelector("dialog[open], [role=dialog][aria-modal=true]")) return false;
          // Dialog hosts can remain mounted even after the sheet has closed.
          for (const host of node.shadowRoot?.querySelectorAll(
            "ha-more-info-dialog, ha-dialog, ha-dialog-box, ha-md-dialog"
          ) ?? []) {
            if (host.open === true || host.hasAttribute("open") ||
                host.shadowRoot?.querySelector("dialog[open], ha-dialog[open], [aria-modal=true]")) return false;
          }
          for (const tag of ["home-assistant-main", "ha-drawer", "partial-panel-resolver",
                             "ha-panel-lovelace"]) {
            const next = node.shadowRoot?.querySelector(tag) || node.querySelector(tag);
            if (next) node = next;
          }
          if (node.tagName !== "HA-PANEL-LOVELACE" || !node.lovelace || node.lovelace.editMode ||
              !node.shadowRoot?.querySelector("hui-root")?.getBoundingClientRect().width) return false;
          return JSON.stringify({path:node.urlPath, config:node.lovelace.rawConfig});
        })()
        """
        let result = try? await webView.evaluateJavaScript(probe)
        guard let json = result as? String,
              !Task.isCancelled, webView.url == current, isFrontendOnScreen,
              let image = try? await webView.takeSnapshot(configuration: nil) else {
            Current.Log.verbose("Local dashboard: capture skipped for unavailable or covered panel")
            return false
        }
        let encoded = await Task.detached(priority: .utility) {
            image.jpegData(compressionQuality: 0.82)
        }.value
        guard let bytes = encoded, await canUpdateDashboard(cache), webView.url == current,
              isFrontendOnScreen, connectionState.isReadyForDisplay, onscreenEntityId == nil else {
            Current.Log.verbose("Local dashboard: capture discarded after state change")
            return false
        }
        do {
            try await Task.detached(priority: .utility) {
                try cache.saveConfiguration(json)
                try cache.savePreview(bytes)
            }.value
            Current.Log.verbose("Local dashboard: saved preview")
            return true
        } catch {
            Current.Log.error("Local dashboard: capture write failed")
            return false
        }
    }
}
