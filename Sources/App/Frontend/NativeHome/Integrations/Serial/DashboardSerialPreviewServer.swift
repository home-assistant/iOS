import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Serial panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
final class DashboardSerialPreviewServer {
    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: SerialServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
