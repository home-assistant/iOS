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
    /// Asks the registries for a change a panel makes, as the settings' editors do.
    func registries(_ request: RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    // MARK: Adding a Matter device with this device (`matter/commission` of the external bus)

    /// Whether this device can add a Matter device itself, with the system's own set-up.
    var canAddMatterDevices: Bool { get }
    /// Hands the server's Thread network to the system, for it to put a Thread device on; `nil` for a
    /// server without one. What went wrong, when the system did not take it.
    func handOverThreadNetwork(_ network: HADashboardValue?) async -> String?
    /// Shows the system's set-up of a Matter device, and waits until it is over: the name the user gave
    /// the device there.
    func addMatterDevice() async -> Result<String?, DashboardPanelError>
}
