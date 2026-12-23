import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the registries' editors and the device, entity, helper and integration
/// pages: what they read and change goes to its server.
extension NativeHomeViewModel: DashboardRegistriesHost {
    /// The settings are an administrator's: a request the server only takes from one is not sent
    /// for anybody else.
    func registries(_ request: RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard !request.isAdminOnly || isAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.registries(request)
    }
}
