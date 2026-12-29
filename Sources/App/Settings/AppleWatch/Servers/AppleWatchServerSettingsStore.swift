import Combine
import Foundation
import Shared

/// What the watch app does with each server, for the screens that change it. A change is kept and sent to the
/// watch right away.
@MainActor
final class AppleWatchServerSettingsStore: ObservableObject {
    @Published private var changed: [String: WatchServerSettings]

    init() {
        self.changed = Dictionary(WatchServerSettings.all().map { ($0.serverId, $0) }, uniquingKeysWith: { $1 })
    }

    var hiddenServerIds: Set<String> {
        Set(changed.values.filter { !$0.isShown }.map(\.serverId))
    }

    func settings(for server: Server) -> WatchServerSettings {
        changed[server.identifier.rawValue] ?? WatchServerSettings(serverId: server.identifier.rawValue)
    }

    func setShown(_ isShown: Bool, for server: Server) {
        var settings = settings(for: server)
        settings.isShown = isShown
        save(settings)
    }

    func setShowsHome(_ showsHome: Bool, for server: Server) {
        var settings = settings(for: server)
        settings.showsHome = showsHome
        save(settings)
    }

    private func save(_ settings: WatchServerSettings) {
        do {
            try settings.save()
        } catch {
            Current.Log.error("Failed to save the watch's settings for a server: \(error.localizedDescription)")
            // Has the switch go back to what is kept.
            objectWillChange.send()
            return
        }
        changed[settings.serverId] = settings
        // A hidden server is not counted among those to sign in to.
        AppleWatchSignInStore.shared.objectWillChange.send()
        WatchMirrorPushCoordinator.schedule(reason: .serversChanged)
    }
}
