import Foundation
import Shared

@MainActor
final class ServerAlertsViewModel: ObservableObject {
    @Published private(set) var alerts: [ServerAlert] = []
    @Published private(set) var isLoading = true
    @Published private(set) var failedToLoad = false

    private let fetch: () async throws -> [ServerAlert]

    init(fetch: @escaping () async throws -> [ServerAlert] = { try await Current.serverAlerter.allAlerts() }) {
        self.fetch = fetch
    }

    func load() async {
        isLoading = true
        do {
            alerts = try await fetch()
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
