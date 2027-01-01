import HADashboardUIKit
import ObjectiveC
import SwiftUI

extension DashboardPanelsPreviewHost: DashboardAppsHost {
    private static var appsServerKey: UInt8 = 0

    /// The stand-in for the Supervisor the Apps pages talk to, made the first time it is asked for.
    public var appsServer: DashboardAppsPreviewServer {
        if let server = objc_getAssociatedObject(self, &Self.appsServerKey) as? DashboardAppsPreviewServer {
            return server
        }
        let server = DashboardAppsPreviewServer()
        objc_setAssociatedObject(self, &Self.appsServerKey, server, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return server
    }

    public func apps(_ request: AppsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        appsServer.answer(request)
    }

    public func appsEvents(_ subscription: AppsServerSubscription) -> AsyncStream<HADashboardValue> {
        appsServer.events(subscription)
    }

    public func appsDevices() async -> HADashboardValue? {
        appsServer.devices
    }
}
