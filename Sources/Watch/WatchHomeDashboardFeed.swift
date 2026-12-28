import Foundation
import Shared

/// Keeps what each server's home dashboard is made of ready for the watch, which can't ask the server for
/// it (see `WatchHomeDashboardStore`). It reads the same answers the phone's own native home is made of.
@MainActor
enum WatchHomeDashboardFeed {
    private static var isRefreshing = false
    /// Whether it was asked for again meanwhile.
    private static var isRefreshNeeded = false
    private static let defaultLanguage = "en"

    /// Reads every server again, and sends the watch what changed.
    ///
    /// - Parameters:
    ///   - onlyMissing: leaves out the servers there is something for already.
    ///   - asking: who answers for a server.
    ///   - send: has what changed sent to the watch.
    static func refresh(
        onlyMissing: Bool = false,
        using communicator: WatchConnectivityManager = Communicator.shared,
        asking: (Server) -> any DashboardServerAsking = {
            AppIntentDashboardServer(serverId: $0.identifier.rawValue)
        },
        send: () -> Void = { WatchMirrorPushCoordinator.schedule(reason: .databaseUpdated) }
    ) async {
        // The watch's home dashboard is limited to TestFlight builds while it matures.
        guard Current.isTestFlight else { return }
        // The cached state: the live one waits on the session's queue, and this is the main thread.
        guard case .paired(.installed) = communicator.lastKnownWatchState else { return }
        guard !isRefreshing else {
            isRefreshNeeded = isRefreshNeeded || !onlyMissing
            return
        }
        isRefreshing = true
        defer { isRefreshing = false }

        var onlyMissing = onlyMissing
        repeat {
            isRefreshNeeded = false
            if await readServers(onlyMissing: onlyMissing, asking: asking) {
                send()
            }
            onlyMissing = false
        } while isRefreshNeeded
    }

    /// - Returns: whether any server's home is different from before.
    private static func readServers(
        onlyMissing: Bool,
        asking: (Server) -> any DashboardServerAsking
    ) async -> Bool {
        let servers = Current.servers.all
        let known = onlyMissing ? WatchHomeDashboardStore.serverIds : []
        var hasChanges = false
        for server in servers where Current.api(for: server) != nil && !known.contains(server.identifier.rawValue) {
            let serverId = server.identifier.rawValue
            guard let contents = await contents(
                from: asking(server),
                serverId: serverId,
                componentIcons: componentIcons(for: server)
            ) else { continue }
            do {
                hasChanges = try WatchHomeDashboardStore.save(contents, serverId: serverId) || hasChanges
            } catch {
                Current.Log.error("Failed to keep the home dashboard for the watch: \(error)")
            }
        }
        WatchHomeDashboardStore.removeAll(except: servers.map(\.identifier.rawValue))
        return hasChanges
    }

    /// What a server answers, over what it last did. `nil` when it doesn't.
    static func contents(
        from server: any DashboardServerAsking,
        serverId: String,
        componentIcons: EntityComponentIconsMap?
    ) async -> Data? {
        let loader = DashboardLoader(server: server)
        let previous = WatchHomeDashboardStore.load(serverId: serverId).flatMap(DashboardCacheContents.init(data:))
        let known = await loader.serverResponses(over: previous?.responses ?? [:])
        var data = DashboardServerData()
        data.applyServer(known)
        let responses = await loader.registryResponses(
            over: known,
            components: data.components,
            fallbackLanguage: Bundle.main.preferredLocalizations.first ?? defaultLanguage
        )
        guard var responses else { return nil }
        // Every server has these: one that is missing is an answer that didn't come, not one that is gone.
        for key in [DashboardServerData.Key.devices, DashboardServerData.Key.floors, DashboardServerData.Key.panels] {
            responses[key] = responses[key] ?? known[key]
        }
        return encoded(WatchHomeDashboardIcons.adding(componentIcons, to: responses))
    }

    /// The icons the app already has for a server, or else what it answers.
    private static func componentIcons(for server: Server) async -> EntityComponentIconsMap? {
        let provider = Current.entityComponentIcons()
        if let icons = provider.iconsMap(for: server.identifier.rawValue) {
            return icons
        }
        return await provider.fetch(for: server)
    }

    /// Written the same way every time, so that what didn't change isn't sent again.
    private static func encoded(_ responses: [String: HADashboardValue]) -> Data? {
        let root = [DashboardCacheContents.responsesKey: responses.mapValues(\.anyValue)]
        guard JSONSerialization.isValidJSONObject(root) else { return nil }
        return try? JSONSerialization.data(withJSONObject: root, options: .sortedKeys)
    }
}

private extension DashboardCacheContents {
    /// The field ``DashboardCacheContents/init(data:)`` reads the answers from.
    static let responsesKey = "responses"
}
