import Foundation
import Shared

/// Whether an alert that concerns this user was published recently enough for Settings to show the
/// Alerts entry at the top: one whose versions include this app or one of the servers, or one that
/// names no versions at all.
@MainActor
final class RecentServerAlertsObserver: ObservableObject {
    /// How long after its date an alert counts as recent.
    static let recentInterval: TimeInterval = 7 * 24 * 60 * 60

    @Published private(set) var hasRecentAlert = false

    private let fetch: () async throws -> [ServerAlert]
    private let now: () -> Date

    init(
        fetch: @escaping () async throws -> [ServerAlert] = { try await Current.serverAlerter.allAlerts() },
        now: @escaping () -> Date = Date.init
    ) {
        self.fetch = fetch
        self.now = now
    }

    /// Checks for recent alerts, unless the user turned alert checks off in Privacy.
    func refresh() async {
        guard Current.settingsStore.privacy.alerts else {
            hasRecentAlert = false
            return
        }
        do {
            let cutoff = now().addingTimeInterval(-Self.recentInterval)
            let alerts = try await fetch()
            let appVersion = Current.clientVersion()
            let serverVersions = Current.servers.all.map(\.info.version)
            hasRecentAlert = alerts.contains { alert in
                alert.date >= cutoff && (
                    alert.appliesToAllVersions
                        || alert.applies(toAppVersion: appVersion, serverVersions: serverVersions)
                )
            }
        } catch {
            Current.Log.error("failed to check for recent alerts: \(error)")
        }
    }
}
