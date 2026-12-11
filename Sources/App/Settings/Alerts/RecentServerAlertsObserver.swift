import Foundation
import Shared

/// Whether an alert was published recently enough for Settings to show the Alerts entry at the top.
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
            hasRecentAlert = try await fetch().contains { $0.date >= cutoff }
        } catch {
            Current.Log.error("failed to check for recent alerts: \(error)")
        }
    }
}
