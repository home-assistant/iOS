import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the system's pages, the developer tools and the discovery browsers: what
/// they read, change and follow goes to its server.
extension NativeHomeViewModel: DashboardSystemPagesHost {
    /// These pages are an administrator's, every one: nothing of theirs is sent for anybody else.
    func systemPages(_ request: SystemPagesServerRequest) async -> Result<HADashboardValue, SystemPagesServerError> {
        guard isAdmin else {
            return .failure(SystemPagesServerError())
        }
        return await serverClient.systemPages(request)
    }

    /// Nothing is followed for anybody but an administrator: the stream ends at once.
    func systemPagesEvents(_ subscription: SystemPagesSubscription) -> AsyncStream<HADashboardValue> {
        guard isAdmin else {
            return AsyncStream { $0.finish() }
        }
        return serverClient.systemPagesEvents(subscription)
    }
}
