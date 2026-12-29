import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Infrared panel with: canned answers, for previews, tests and
/// the demo.
@MainActor
final class DashboardInfraredPreviewServer {
    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: InfraredServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
