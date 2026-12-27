import Shared
import WebKit

extension WebViewController {
    private static let canPreviewDashboard: String? = {
        guard let url = Bundle.main.url(forResource: "DashboardPreview", withExtension: "js") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }()

    // A load can start before layout. Check again when the web view gets its window,
    // a split view is resized or a fold changes the safe area without rotating.
    func updateDashboardViewport() {
        guard Current.settingsStore.dashboardPreviewEnabled, let web = webView else { return }
        let size = web.window?.bounds.size ?? web.bounds.size
        let insets = web.window?.safeAreaInsets ?? .zero
        guard size != dashboardViewport || insets != dashboardInsets else { return }
        let resizing = dashboardViewport != .zero
        dashboardViewport = size
        dashboardInsets = insets
        if let url = overlayState?.dashboardRequestURL {
            restoreDashboardPreview(for: url, resizing: resizing)
        }
        scheduleDashboardCapture()
    }

    // WebKit redirects and in-page navigation do not necessarily call load(request:).
    // Stop presenting the previous route as soon as the page moves away from it.
    func dashboardURLDidChange(to url: URL?) {
        guard let overlayState, let request = overlayState.dashboardRequestURL else { return }
        guard let url, request.baseIsEqual(to: url), let destination = dashboardStore(for: url) else {
            overlayState.resetDashboard()
            return
        }
        if let preview = overlayState.dashboardPreview {
            guard destination.contains(preview) else {
                overlayState.resetDashboard()
                return
            }
            overlayState.dashboardRequestURL = url
        } else if request.path != url.path {
            restoreDashboardPreview(for: url)
        }
    }

    func cancelDashboardCapture() {
        dashboardCaptureTask?.cancel()
        dashboardCaptureTask = nil
    }

    // One early capture and a second pass for lazy cards. Never poll an idle dashboard.
    @objc func scheduleDashboardCapture() {
        cancelDashboardCapture()
        guard allowsDashboardPreview, connectionState.isReadyForDisplay else { return }
        dashboardCaptureTask = Task { [weak self] in
            for delay in [1, 4] {
                do {
                    try await Task.sleep(for: .seconds(delay))
                } catch {
                    return
                }
                guard let self, !Task.isCancelled else { return }
                await captureDashboard()
            }
        }
    }

    func captureDashboard() async {
        guard let web = webView, let url = web.url, !url.path.isEmpty, url.path != "/",
              let store = dashboardStore(for: url), let script = Self.canPreviewDashboard else { return }
        let bounds = web.bounds
        func stillVisible() -> Bool {
            !Task.isCancelled && web === webView && web.url == url && !web.isLoading &&
                web.bounds == bounds && bounds.width > 0 && bounds.height > 0 &&
                web.window?.isHidden == false && !web.isHidden && web.scrollView.zoomScale == 1 &&
                connectionState.isReadyForDisplay &&
                isFrontendOnScreen && onscreenEntityId == nil && overlayState?.isMoreInfoDialogOpen != true &&
                overlayState?.emptyState == nil && allowsDashboardPreview
        }
        // Share one deadline across the two page checks and the capture.
        let deadline = ContinuousClock.now + .seconds(3)
        func pageIsReady() async -> Bool {
            let ready: Bool? = await Self.webKitReply(by: deadline) { reply in
                web.evaluateJavaScript(script) { result, _ in reply(result as? Bool) }
            }
            return ready == true
        }
        guard stillVisible(), await pageIsReady(), stillVisible() else { return }

        // Capture the web view alone. Cap the longest edge in pixels on large Retina displays.
        let configuration = WKSnapshotConfiguration()
        configuration.rect = bounds
        configuration.afterScreenUpdates = true
        let pixels = max(bounds.width, bounds.height) * web.traitCollection.displayScale
        if pixels > 2560 {
            configuration.snapshotWidth = NSNumber(value: bounds.width * 2560 / pixels)
        }
        let savedAt = Date()
        // A dialog can open while WebKit takes the picture. Check both sides of the snapshot.
        let picture: UIImage? = await Self.webKitReply(by: deadline) { reply in
            web.takeSnapshot(with: configuration) { image, _ in reply(image) }
        }
        guard let image = picture, stillVisible(), await pageIsReady(), stillVisible() else { return }
        let jpeg = await Task.detached(priority: .utility) {
            Self.dashboardJPEG(image, viewport: bounds.size)
        }.value
        // Recheck identity, network, window and cache generation after all async work.
        guard let jpeg, stillVisible(), dashboardStore(for: url) == store else { return }
        store.save(jpeg, now: savedAt)
    }

    // WebKit can successfully return a completely black or white frame before the
    // first paint. Check a tiny thumbnail off the main thread before replacing a good image.
    nonisolated static func dashboardJPEG(_ image: UIImage, viewport: CGSize) -> Data? {
        let side = 48
        guard let frame = image.cgImage, viewport.width > 0, viewport.height > 0 else { return nil }
        // WebKit rounds a fractional output size up, leaving an unpainted column or row.
        // Keep only whole pixels before JPEG turns that padding into a black line.
        let width = CGFloat(frame.width)
        let height = CGFloat(frame.height)
        let content = CGRect(
            x: 0, y: 0,
            width: min(width, floor(height * viewport.width / viewport.height)),
            height: min(height, floor(width * viewport.height / viewport.width))
        )
        guard width - content.width <= 1, height - content.height <= 1,
              let source = frame.cropping(to: content) else { return nil }
        var pixels = [UInt8](repeating: 0, count: side * side)
        pixels.withUnsafeMutableBytes { buffer in
            let context = CGContext(
                data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
            )
            context?.interpolationQuality = .high
            context?.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        guard let darkest = pixels.min(), let lightest = pixels.max(), lightest - darkest > 2 else { return nil }
        return UIImage(cgImage: source).jpegData(compressionQuality: 0.9)
    }

    private var allowsDashboardPreview: Bool {
        Current.settingsStore.dashboardPreviewEnabled && !Current.isCatalyst &&
            !isRetired && !didLogOut && !didEnterBackgroundSinceLastActivation &&
            presentedPath == nil && connectionState != .authInvalid &&
            untrustedServerTrust == nil && clientCertificateIssue == nil
    }

    func dashboardStore(for url: URL) -> DashboardPreviewStore? {
        guard allowsDashboardPreview, let web = webView else { return nil }
        var route = server.info.connection
        guard let active = route.evaluateActiveURL(), active.baseIsEqual(to: url) else { return nil }
        var allowedHTTP: URL?
        if url.scheme == "http" {
            // A cached home SSID can outlive the Wi-Fi connection that supplied it.
            guard Current.connectivity.simpleNetworkType() == .wifi else { return nil }
            let network = Current.connectivity.lastKnownNetworkState()
            if route.isOnInternalNetwork(using: network) {
                allowedHTTP = route.address(for: .internal)
            } else if active.isLocal,
                      route.internalSSIDs?.isEmpty != false, route.internalHardwareAddresses?.isEmpty != false,
                      [route.address(for: .internal), route.address(for: .external)]
                      .contains(where: { $0?.baseIsEqual(to: active) == true }) {
                // A standalone build may have no Wi-Fi name entitlement. Respect configured home
                // networks and the normal connection policy. Never select another server here.
                allowedHTTP = active
            }
        }
        return DashboardPreviewStore(
            serverID: server.identifier.rawValue,
            login: server.info.token.refreshToken,
            version: server.info.version.description,
            url: url,
            trustedInternalURL: allowedHTTP,
            windowSize: web.window?.bounds.size ?? web.bounds.size,
            safeArea: web.window?.safeAreaInsets ?? .zero
        )
    }

    func restoreDashboardPreview(for url: URL?, resizing: Bool = false) {
        guard let overlayState else { return }
        overlayState.resetDashboard()
        guard let url, allowsDashboardPreview, !UIAccessibility.isVoiceOverRunning,
              overlayState.emptyState == nil, !overlayState.showsNoActiveURL else { return }
        // The first request can arrive before there is a usable frame.
        guard let store = dashboardStore(for: url) else {
            if webView?.bounds.isEmpty == true { overlayState.dashboardRequestURL = url }
            return
        }
        overlayState.dashboardRequestURL = url
        overlayState.dashboardRead = Task { [weak self, weak overlayState] in
            // A continuous resize can deliver dozens of layouts. Decode only once it settles.
            if resizing { try? await Task.sleep(for: .milliseconds(100)) }
            guard !Task.isCancelled, let preview = await store.read(), !Task.isCancelled,
                  let self, let overlayState, self.overlayState === overlayState,
                  dashboardStore(for: url) == store, overlayState.emptyState == nil,
                  !overlayState.showsNoActiveURL, store.contains(preview), preview.expiresAt > Date() else { return }
            overlayState.dashboardPreview = preview
        }
    }
}
