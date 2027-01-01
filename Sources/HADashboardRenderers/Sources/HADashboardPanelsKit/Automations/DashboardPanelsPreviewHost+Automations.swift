import HADashboardUIKit
import SwiftUI

/// The preview host answers the editors, traces and blueprints with
/// ``DashboardAutomationsPreviewFixtures``. What a page would change on the server is not.
extension DashboardPanelsPreviewHost: DashboardAutomationsHost {
    public func automations(_ request: AutomationsServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        DashboardAutomationsPreviewFixtures.answer(request)
    }

    public func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            for message in DashboardAutomationsPreviewFixtures.messages(subscription) {
                continuation.yield(message)
            }
            continuation.finish()
        }
    }
}
