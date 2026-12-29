import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home is what hosts the built-in pages: they read the server through it, keep their
/// choices under its server, and are drawn inside its surroundings.
extension NativeHomeViewModel: DashboardPanelsHost {
    var storageKey: String {
        server.identifier.rawValue
    }

    var isShowingMapOverview: Bool {
        get { router.isShowingMapOverview }
        set { router.isShowingMapOverview = newValue }
    }

    var discoveredFlowIds: [String] {
        discoveredFlows.keys.sorted()
    }

    func surroundings() -> NativeHomeSurroundings {
        NativeHomeSurroundings(viewModel: self)
    }

    func presentations(transitionNamespace: Namespace.ID) -> NativeHomePresentations {
        NativeHomePresentations(viewModel: self, transitionNamespace: transitionNamespace, isOnTop: true)
    }

    func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> NativeDashboardViewPickerModifier {
        NativeDashboardViewPickerModifier(title: title, views: views, selection: selection, onSelect: onSelect)
    }

    func presentUnavailable(_ name: String) {
        router.present(unavailable: name)
    }

    func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError> {
        await serverClient.browseMedia(player: player, item: item)
    }

    func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        await serverClient.resolveMedia(contentId: contentId)
    }

    /// Reads or changes what the profile shows. Once the user's language, formats or theme are
    /// saved, or their own name or picture, everything the pages are drawn from is read again, as the
    /// server now holds it.
    func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let result = await serverClient.profile(request)
        let changesUser = if case .updateOwnProfile = request { true } else { false }
        if case .success = result, request.changesHowPagesAreDrawn || changesUser {
            await reload()
        }
        return result
    }

    func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await serverClient.config(request)
    }

    func system(_ request: SystemServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await serverClient.system(request)
    }

    func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        serverClient.events(ofType: eventType)
    }

    func bootstrapProgress() -> AsyncStream<HADashboardValue> {
        serverClient.bootstrapProgress()
    }

    func dataEntryFlow(_ request: DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        await serverClient.dataEntryFlow(request, language: context.presenter.language.identifier)
    }

    /// Nothing is lost by the button itself: it leads to the app's settings.
    var isLogOutDestructive: Bool { false }

    /// The app keeps its servers in its own settings: logging out of one is done there.
    func logOut() {
        onLogOut?()
    }

    func serverURL(_ path: String) async -> URL? {
        if let url = URL(string: path), url.scheme != nil {
            return url
        }
        guard let base = await server.activeURL() else {
            return nil
        }
        return Self.serverURL(path, base: base)
    }

    /// A path of the server's under its address. A server-absolute path (`/media/local/a.mp3`)
    /// stays under the address's own path, as a server installed under one (`/ha`) serves it, and
    /// keeps its query.
    nonisolated static func serverURL(_ path: String, base: URL) -> URL? {
        guard var components = URLComponents(url: base, resolvingAgainstBaseURL: false),
              let relative = URLComponents(string: path) else {
            return nil
        }
        let basePath = components.percentEncodedPath.hasSuffix("/")
            ? String(components.percentEncodedPath.dropLast())
            : components.percentEncodedPath
        let relativePath = relative.percentEncodedPath
        components.percentEncodedPath = basePath + (relativePath.hasPrefix("/") ? "" : "/") + relativePath
        components.percentEncodedQuery = relative.percentEncodedQuery
        components.percentEncodedFragment = relative.percentEncodedFragment
        return components.url
    }
}
