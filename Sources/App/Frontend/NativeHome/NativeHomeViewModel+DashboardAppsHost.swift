import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the Apps pages (the Supervisor's apps: the installed ones, the store and an
/// app's pages): what they read, change and follow goes to its server.
extension NativeHomeViewModel: DashboardAppsHost {
    /// These pages are an administrator's, on a server that has the Supervisor: nothing of theirs
    /// is sent for anybody else or to any other server, least of all what cannot be taken back.
    func apps(_ request: AppsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard hasApps else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.apps(request)
    }

    /// The Supervisor's events, which nobody but an administrator of a server with the Supervisor
    /// follows.
    func appsEvents(_ subscription: AppsServerSubscription) -> AsyncStream<HADashboardValue> {
        guard hasApps else {
            return AsyncStream { $0.finish() }
        }
        return serverClient.appsEvents(subscription)
    }
}
