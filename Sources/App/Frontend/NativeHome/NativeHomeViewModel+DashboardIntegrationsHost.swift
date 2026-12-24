import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the connectivity list and the integrations' panels (Zigbee, Z-Wave,
/// Matter, Thread, Bluetooth, MQTT, infrared, radio frequency, Modbus): what they read, change and
/// follow goes to its server.
extension NativeHomeViewModel: DashboardIntegrationsHost {
    /// These pages are an administrator's, as every page of the server's settings is: nothing of
    /// theirs is sent for anybody else, least of all what cannot be taken back.
    func integrations(_ request: IntegrationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard isAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.integrations(request)
    }

    /// What a panel follows on the server. Nobody but an administrator follows anything, or starts
    /// what some of these start.
    func integrationsEvents(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue> {
        guard isAdmin else {
            return AsyncStream { $0.finish() }
        }
        return serverClient.integrationsEvents(subscription)
    }
}
