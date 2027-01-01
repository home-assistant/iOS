import HADashboardUIKit
import SwiftUI

/// What the Apps pages need from the app that shows them, beyond what every page does.
///
/// The pages are for administrators of a server that has the Supervisor (``hasApps``): the host
/// leads to them only then, as the frontend does.
@MainActor
public protocol DashboardAppsHost: DashboardPanelsHost {
    /// Reads what the pages show, or asks the Supervisor to do what they offer: the WebSocket
    /// command `supervisor/api` or a call to the REST API, as the request's message says. The
    /// answer (`null` for a request that answers nothing, a string for the REST API's text), or
    /// what the server said went wrong.
    func apps(_ request: AppsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    /// What the server sends for a subscription, message by message, until it ends it or the
    /// stream is let go, which unsubscribes.
    func appsEvents(_ subscription: AppsServerSubscription) -> AsyncStream<HADashboardValue>

    /// The device registry's list, in which an app's page finds the app's device and so the entity
    /// that updates it. The registry the other settings' pages read, unless the host has it at hand.
    func appsDevices() async -> HADashboardValue?
}

public extension DashboardAppsHost {
    func appsDevices() async -> HADashboardValue? {
        try? await config(.devices).get()
    }

    /// Whether the server runs the Supervisor's integration (`hassio`).
    var hasSupervisor: Bool {
        context.hass.components.contains("hassio")
    }

    /// Whether the pages are offered: to an administrator, on a server that runs the Supervisor's
    /// integration (`hassio`).
    var hasApps: Bool {
        context.hass.user?.isAdmin == true && hasSupervisor
    }
}
