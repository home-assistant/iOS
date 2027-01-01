import Foundation
import HADashboardUIKit
import ObjectiveC

/// The preview host answers the dashboards slice's pages from a ``DashboardsPreviewServer`` of its
/// own, made the first time it is asked for.
extension DashboardPanelsPreviewHost: DashboardDashboardsHost {
    private static var serverKey: UInt8 = 0

    /// What the dashboards slice's pages read and change.
    public var dashboardsServer: DashboardsPreviewServer {
        if let server = objc_getAssociatedObject(self, &Self.serverKey) as? DashboardsPreviewServer {
            return server
        }
        let server = DashboardsPreviewServer()
        objc_setAssociatedObject(self, &Self.serverKey, server, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return server
    }

    public func dashboards(_ request: DashboardsServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        dashboardsServer.answer(request)
    }
}
