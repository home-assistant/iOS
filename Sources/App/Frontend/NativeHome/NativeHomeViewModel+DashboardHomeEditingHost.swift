import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the editors around the home dashboard (the home's own, its shortcuts',
/// the notice about the new overview): what they read and save goes to its server.
extension NativeHomeViewModel: DashboardHomeEditingHost {
    /// What only an administrator may ask is refused for anybody else, without being sent. What
    /// is saved for everyone comes back through the home's own subscription, which draws it.
    func homeEditing(_ request: HomeEditingServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard isAdmin || !request.requiresAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.homeEditing(request)
    }
}
