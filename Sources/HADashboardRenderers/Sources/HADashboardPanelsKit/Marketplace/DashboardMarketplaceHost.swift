import HADashboardUIKit
import SwiftUI

/// What the Marketplace's pages need from the app that shows them, beyond what every page does.
///
/// The pages are for administrators of a server that runs the Marketplace (``hasMarketplace``).
/// One of a server without it says so, as the frontend's panel does.
@MainActor
public protocol DashboardMarketplaceHost: DashboardPanelsHost {
    /// Sends one of the Marketplace's WebSocket commands
    /// (``MarketplaceServerRequest/webSocketMessage``): the server's answer (`null` for a command
    /// that answers nothing), or the error it gave, read with ``MarketplaceServerError/init(value:)``.
    ///
    /// A request that ``MarketplaceServerRequest/changesServer`` is never to be sent twice, and an
    /// install can take minutes: the server answers once it is done.
    func marketplace(_ request: MarketplaceServerRequest) async -> Result<HADashboardValue, MarketplaceServerError>

    /// What the server sends for a subscription, message by message, until the stream is let go,
    /// which unsubscribes. A host that connects again subscribes again in the same stream.
    func marketplaceEvents(_ subscription: MarketplaceServerSubscription) -> AsyncStream<HADashboardValue>

    /// The server's config entries, to tell which installed integrations are in use.
    func marketplaceConfigEntries() async -> Result<[ConfigEntry], DashboardPanelError>

    /// Deletes a config entry (`DELETE config/config_entries/entry/<id>`), before the integration it
    /// sets up is uninstalled. What went wrong; `nil` once it is deleted.
    func deleteMarketplaceConfigEntry(_ entryId: String) async -> DashboardPanelError?

    /// Reads what the server calls the integrations' categories and the ways they connect, for the words the
    /// pages are given (``DashboardMarketplaceStrings/integrationCategoryName``). Asked for before the list
    /// is shown, each time it is read from the start.
    func loadMarketplaceWords() async

    /// Whether the host draws dashboards with the resources a Marketplace dashboard card is part of,
    /// so that a new one asks to reload them.
    var reloadsMarketplaceResources: Bool { get }
    /// Loads the dashboards' resources again (the frontend reloads the browser).
    func reloadMarketplaceResources()
}

public extension DashboardMarketplaceHost {
    func marketplaceConfigEntries() async -> Result<[ConfigEntry], DashboardPanelError> {
        await config(.configEntries(types: [])).map(ConfigEntry.list(from:))
    }

    func loadMarketplaceWords() async {}

    var reloadsMarketplaceResources: Bool { false }

    func reloadMarketplaceResources() {}

    /// Whether the server runs the Marketplace.
    var runsMarketplace: Bool {
        context.hass.components.contains(MarketplaceEntryStanding.domain)
    }

    /// Whether the pages are offered: to an administrator, on a server that runs the Marketplace.
    var hasMarketplace: Bool {
        context.hass.user?.isAdmin == true && runsMarketplace
    }
}

public extension DashboardMarketplaceHost where Self: DashboardRegistriesHost {
    func deleteMarketplaceConfigEntry(_ entryId: String) async -> DashboardPanelError? {
        switch await registries(.deleteConfigEntry(entryId: entryId)) {
        case .success: nil
        case let .failure(error): error
        }
    }
}
