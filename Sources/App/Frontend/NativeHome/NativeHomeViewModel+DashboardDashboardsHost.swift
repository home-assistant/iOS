import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the dashboards' settings, their resources, the energy configuration and
/// the profile's sheets (the sidebar's editor, a multi-factor authentication module's set-up):
/// what they read and change goes to its server.
extension NativeHomeViewModel: DashboardDashboardsHost {
    /// What only an administrator may ask is refused for anybody else, without being sent. Once a
    /// change is made that the app draws from (the dashboards and panels, the sidebar, the energy
    /// sources), the app reads its own copies again.
    func dashboards(_ request: DashboardsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard isAdmin || !request.requiresAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        let result = await serverClient.dashboards(request)
        if case .success = result {
            await refresh(after: request)
        }
        return result
    }

    /// What the app reads again after a change of the pages'.
    nonisolated static func refreshes(after request: DashboardsServerRequest) -> NativeHomeDashboardsRefresh? {
        switch request {
        case .createDashboard, .updateDashboard, .deleteDashboard, .updatePanel, .saveSystemData(.core, _),
             .saveUserData(.core, _), .saveUserData(.sidebar, _):
            .panels
        case .saveEnergyPreferences:
            .energy
        case let .saveDashboardConfig(urlPath, _), let .deleteDashboardConfig(urlPath):
            .dashboard(urlPath: urlPath)
        default:
            nil
        }
    }

    private func refresh(after request: DashboardsServerRequest) async {
        switch Self.refreshes(after: request) {
        case .panels:
            // The panels, and with them which pages are dashboards; the bar's items are its own.
            onSidebarChanged?()
            await reload()
        case .energy:
            await reload()
        case let .dashboard(urlPath):
            // Its editor saves at every change, and has it read again as it closes.
            if router.editedDashboard == nil {
                await rereadDashboard(urlPath: urlPath ?? DashboardEditorAddress.overview)
            }
        case nil:
            break
        }
    }
}
