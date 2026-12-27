import HADashboardPanelsKit
import SwiftUI

/// What the connectivity list and the integrations' panels (Zigbee, Z-Wave, Matter, Thread,
/// Bluetooth, MQTT…) need from the app that shows them, besides what every page needs.
///
/// A request knows what it is on the wire (``IntegrationPanelRequest/message``), whether it
/// changes anything (``IntegrationPanelRequest/changesServer``) and whether it cannot be taken
/// back (``IntegrationPanelRequest/isDestructive``); the pages ask before sending one that cannot.
@MainActor
protocol DashboardIntegrationsHost: DashboardPanelsHost {
    /// Reads what an integration's panel shows, or asks the server to do what it offers: the
    /// server's answer (`null` for a request that answers nothing), or what it said went wrong.
    func integrations(_ request: IntegrationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    /// What the server sends to a subscription of an integration's panel, from now until whoever
    /// reads stops: the subscription is closed on the server when the stream is let go. A stream
    /// that ends by itself says the server closed it, or refused it.
    func integrationsEvents(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue>
}
