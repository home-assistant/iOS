import Foundation
import HADashboardUIKit
import ObjectiveC

/// The preview host answers the editors around the home dashboard from a
/// ``HomeEditingPreviewServer`` of its own, made the first time it is asked for.
extension DashboardPanelsPreviewHost: DashboardHomeEditingHost {
    private static var homeEditingServerKey: UInt8 = 0

    /// What the editors around the home dashboard read and save.
    public var homeEditingServer: HomeEditingPreviewServer {
        if let server = objc_getAssociatedObject(self, &Self.homeEditingServerKey) as? HomeEditingPreviewServer {
            return server
        }
        let server = HomeEditingPreviewServer()
        objc_setAssociatedObject(self, &Self.homeEditingServerKey, server, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return server
    }

    public func homeEditing(_ request: HomeEditingServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        homeEditingServer.answer(request)
    }
}
