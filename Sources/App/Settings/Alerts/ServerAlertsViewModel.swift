import Foundation
import Shared

/// Lists the alerts that concern the user: those naming no versions at all, which concern everyone, and
/// those whose versions cover one of their servers, badged with its name, or this app.
@MainActor
final class ServerAlertsViewModel: ObservableObject {
    @Published private(set) var items: [ServerAlertListItem] = []
    @Published private(set) var isLoading = true
    @Published private(set) var failedToLoad = false

    private let fetch: () async throws -> [ServerAlert]
    private let servers: () -> [Server]
    private let appVersion: () -> Version

    init(
        fetch: @escaping () async throws -> [ServerAlert] = { try await Current.serverAlerter.allAlerts() },
        servers: @escaping () -> [Server] = { Current.servers.all },
        appVersion: @escaping () -> Version = { Current.clientVersion() }
    ) {
        self.fetch = fetch
        self.servers = servers
        self.appVersion = appVersion
    }

    func load() async {
        isLoading = true
        do {
            let alerts = try await fetch()
            let servers = servers()
            let appVersion = appVersion()
            items = alerts.compactMap { alert in
                let affected = servers.filter { alert.core.shouldTrigger(for: $0.info.version) }.map(\.info.name)
                guard alert.appliesToAllVersions || !affected.isEmpty || alert.ios.shouldTrigger(for: appVersion) else { return nil }
                return ServerAlertListItem(alert: alert, affectedServerNames: affected)
            }
            failedToLoad = false
        } catch {
            Current.Log.error("failed to load alerts: \(error)")
            failedToLoad = true
        }
        isLoading = false
    }

    func open(_ alert: ServerAlert) {
        URLOpener.shared.open(alert.url, options: [:], completionHandler: nil)
    }
}
