import Combine
import Shared
import UIKit
@preconcurrency import WebKit

extension WebViewController {
    @objc nonisolated func dashboardCleared(_ notification: Notification) {
        let id = notification.object as? String
        if Thread.isMainThread {
            MainActor.assumeIsolated { clearDashboard(for: id) }
        } else {
            Task { @MainActor in self.clearDashboard(for: id) }
        }
    }

    private func clearDashboard(for id: String?) {
        guard id == nil || id == server.identifier.rawValue else { return }
        discardLocalDashboard()
    }

    @objc func dashboardEnabled() {
        guard connectionState.isReadyForDisplay else { return }
        dashboardDidConnect()
    }

    func cancelDashboardFallback() {
        dashboardFallback?.cancel()
        dashboardFallback = nil
        dashboardNavigation = nil
    }

    func trackDashboardRoute(_ url: URL) {
        guard let start = dashboardStartURL ?? dashboardCache?.url else { return }
        if dashboardNavigation != nil, !Self.sameDashboardRequest(url, start) { cancelDashboardFallback() }
        guard url.baseIsEqual(to: start), !url.path.isEmpty, url.path != "/" else { return }
        if dashboardCaptureURL == nil { dashboardCaptureURL = url }
        if dashboardCaptureURL != url { dashboardCapture?.cancel() }
    }

    private var dashboardAccessBlocked: Bool {
        connectionState == .authInvalid || untrustedServerTrust != nil || clientCertificateIssue != nil
    }

    func discardLocalDashboard() {
        dashboardPrefetch?.task.cancel()
        dashboardPrefetch = nil
        dashboardDecode?.cancel()
        overlayState?.dashboardPreview = nil
        dashboardPreviewObserver = nil
        dashboardCapture?.cancel()
        cancelDashboardFallback()
        if dashboardCache != nil { Current.Log.verbose("Local dashboard: clearing active entry") }
        dashboardCache = nil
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
        guard let url = components.url, let cache = dashboardStore(for: url), cache.allowsPreview else { return }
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
        dashboardStartURL = request.url
        dashboardCaptureURL = nil
        guard !dashboardAccessBlocked, !Current.isCatalyst, Current.settingsStore.localDashboardEnabled,
              let url = request.url, let cache = dashboardStore(for: url), cache.allowsPreview else {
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
                  !dashboardAccessBlocked, Current.settingsStore.localDashboardEnabled,
                  let overlayState else { return }
            showDashboardPreview(image, date: date, state: overlayState)
        }
        guard cache.allowsFrontend else {
            load(request: request)
            return
        }
        let page = await Task.detached(priority: .userInitiated) { cache.page() }.value
        guard !Task.isCancelled, !isRetired, !didLogOut, !isAppInBackground() else { return }
        guard !dashboardAccessBlocked, dashboardCache == cache, Current.settingsStore.localDashboardEnabled,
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
        let navigation = webView.loadSimulatedRequest(request, response: response, responseData: data)
        dashboardNavigation = navigation
        dashboardFallback = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled, let self, dashboardNavigation === navigation,
                  let active = await server.webviewURL(), active.baseIsEqual(to: url),
                  !Task.isCancelled, dashboardNavigation === navigation, !dashboardAccessBlocked,
                  !isRetired, !didLogOut, !isAppInBackground(), dashboardCache == cache,
                  let current = webView.url, Self.sameDashboardRequest(current, url) else { return }
            cache.removePage()
            load(request: request)
        }
    }

    /// The snapshot represents the WKWebView bounds, not the safe area of the standby sheet.
    /// Pin all four edges to the source view so rotation and status bar changes move both together.
    func showDashboardPreview(_ image: UIImage, date: Date, state: WebFrontendOverlayState) {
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
        let wasHidden = webView.accessibilityElementsHidden
        webView.accessibilityElementsHidden = true
        state.dashboardPreview = (image, date)
        dashboardPreviewObserver = state.$dashboardPreview.sink { [weak cover, weak webView] value in
            guard value == nil, let cover else { return }
            cover.removeFromSuperview()
            webView?.accessibilityElementsHidden = wasHidden
        }
        Current.Log.info("Local dashboard: preview ready")
    }

    func dashboardStore(for url: URL) -> LocalDashboardCache? {
        // The active-URL lookup already refreshed network information before startDashboard.
        let connection = server.info.connection
        let home = url.scheme == "http" && connection.isOnInternalNetwork(
            using: Current.connectivity.lastKnownNetworkState()
        )
        return LocalDashboardCache(
            serverID: server.identifier.rawValue,
            login: server.info.token.refreshToken,
            version: server.info.version.description,
            url: url,
            internalURL: connection.address(for: .internal),
            isOnHomeNetwork: home
        )
    }

    private static func sameDashboardRequest(_ lhs: URL, _ rhs: URL) -> Bool {
        lhs == rhs || (
            lhs.baseIsEqual(to: rhs) && lhs.path.count <= 1 && rhs.path.count <= 1 &&
                lhs.query == rhs.query && lhs.fragment == rhs.fragment
        )
    }

    private func activeDashboard(for current: URL) -> LocalDashboardCache? {
        var route = server.info.connection
        let start = dashboardStartURL ?? current
        guard let active = route.evaluateActiveURL(), active.baseIsEqual(to: current),
              start.baseIsEqual(to: current), let cache = dashboardStore(for: start),
              cache.allowsPreview else { return nil }
        return cache
    }

    func dashboardDidConnect() {
        cancelDashboardFallback()
        // A connected socket can precede the first rendered card by seconds.
        // Leave the preview mounted through the loader's hand-off to the live view.
        guard connectionState == .loaded || server.info.version < .frontendLoadedExternalBus else { return }
        dashboardDecode?.cancel()
        guard Current.settingsStore.localDashboardEnabled, !Current.isCatalyst, !isRetired,
              !didLogOut, !dashboardAccessBlocked, presentedPath == nil, let current = webView?.url else { return }
        guard let cache = dashboardCache ?? activeDashboard(for: current) else { return }
        dashboardCache = cache
        trackDashboardRoute(current)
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
            var retries = 2
            while !Task.isCancelled, self?.dashboardCache == cache {
                if let current = self?.webView.url {
                    guard self?.dashboardCaptureURL == nil || self?.dashboardCaptureURL == current else { return }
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
    func fillDashboardPage(_ cache: LocalDashboardCache, config: URLSessionConfiguration = .ephemeral) async {
        guard cache.allowsFrontend, await canUpdateDashboard(cache) else { return }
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
        if cache.url.scheme == "http", cache.allowsPreview {
            await Current.connectivity.refreshNetworkInformation()
        }
        return !dashboardAccessBlocked && !Task
            .isCancelled && !isRetired && !didLogOut && !isAppInBackground() && dashboardCache == cache &&
            Current.settingsStore.localDashboardEnabled && dashboardStore(for: cache.url) == cache
    }

    func captureDashboard(_ cache: LocalDashboardCache, current: URL) async -> Bool {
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
                             "ha-panel-lovelace, ha-panel-home"]) {
            const next = node.shadowRoot?.querySelector(tag) || node.querySelector(tag);
            if (next) node = next;
          }
          if (node.shadowRoot?.querySelector("dialog[open], ha-dialog[open], [aria-modal=true]")) return false;
          if (node.tagName === "HA-PANEL-HOME") {
            return node.shadowRoot?.childElementCount && node.getBoundingClientRect().width ? "home" : false;
          }
          if (node.tagName !== "HA-PANEL-LOVELACE" || !node.lovelace || node.lovelace.editMode ||
              !node.shadowRoot?.querySelector("hui-root")?.getBoundingClientRect().width) return false;
          return JSON.stringify({path:node.urlPath, config:node.lovelace.rawConfig});
        })()
        """
        let result = try? await webView.evaluateJavaScript(probe)
        guard let json = result as? String,
              !Task.isCancelled, webView.url == current, isFrontendOnScreen,
              let image = try? await webView.takeSnapshot(configuration: nil),
              await (try? webView.evaluateJavaScript(probe)) as? String == json else {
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
                if json != "home" { try cache.saveConfiguration(json) }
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
