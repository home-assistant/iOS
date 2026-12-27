import Foundation
import HADashboardPanelsKit

/// What the preview host answers the LoRaWAN panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
final class DashboardLoRaWANPreviewServer {
    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: LoRaWANServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }

    /// What the server sends to a subscription, then nothing more.
    func events(_ subscription: LoRaWANServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }
}
