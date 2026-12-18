import HADashboardPanels
import HADashboardUI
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

    func serverURL(_ path: String) async -> URL? {
        if let url = URL(string: path), url.scheme != nil {
            return url
        }
        guard let base = await server.activeURL() else {
            return nil
        }
        return URL(string: path, relativeTo: base)?.absoluteURL
    }
}
