import HADashboardPanelsKit
import ObjectiveC
import SwiftUI

/// The preview host answers the integrations' panels from a canned server of its own
/// (``DashboardIntegrationsPreviewServer``), made the first time it is asked for.
extension DashboardPanelsPreviewHost: DashboardIntegrationsHost {
    private static var integrationsServerKey: UInt8 = 0

    /// What the integrations' panels read and change on this host.
    var integrationsServer: DashboardIntegrationsPreviewServer {
        if let server = objc_getAssociatedObject(self, &Self.integrationsServerKey)
            as? DashboardIntegrationsPreviewServer {
            return server
        }
        let server = DashboardIntegrationsPreviewServer()
        objc_setAssociatedObject(self, &Self.integrationsServerKey, server, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return server
    }

    func integrations(_ request: IntegrationsServerRequest) async
        -> Result<HADashboardValue, DashboardPanelError> {
        integrationsServer.answer(request)
    }

    func integrationsEvents(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue> {
        integrationsServer.events(subscription)
    }

    func registries(_ request: RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        .success(RegistriesPreviewFixtures.answer(request))
    }

    var canAddMatterDevices: Bool { false }

    func handOverThreadNetwork(_ network: HADashboardValue?) async -> String? {
        nil
    }

    func addMatterDevice() async -> Result<String?, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }
}
