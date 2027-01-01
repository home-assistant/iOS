import HADashboardUIKit
import ObjectiveC
import SwiftUI

extension DashboardPanelsPreviewHost: DashboardMarketplaceHost {
    private static var marketplaceServerKey: UInt8 = 0

    /// The stand-in for the Marketplace its pages talk to, made the first time it is asked for.
    public var marketplaceServer: DashboardMarketplacePreviewServer {
        if let server = objc_getAssociatedObject(self, &Self.marketplaceServerKey)
            as? DashboardMarketplacePreviewServer {
            return server
        }
        let server = DashboardMarketplacePreviewServer()
        objc_setAssociatedObject(self, &Self.marketplaceServerKey, server, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return server
    }

    public func marketplace(
        _ request: MarketplaceServerRequest
    ) async -> Result<HADashboardValue, MarketplaceServerError> {
        marketplaceServer.answer(request)
    }

    public func marketplaceEvents(_ subscription: MarketplaceServerSubscription) -> AsyncStream<HADashboardValue> {
        marketplaceServer.events(subscription)
    }

    public func marketplaceConfigEntries() async -> Result<[ConfigEntry], DashboardPanelError> {
        marketplaceServer.configEntries()
    }

    public func deleteMarketplaceConfigEntry(_ entryId: String) async -> DashboardPanelError? {
        marketplaceServer.deleteConfigEntry(entryId)
    }

    public var reloadsMarketplaceResources: Bool {
        marketplaceServer.reloadsResources
    }

    public func reloadMarketplaceResources() {
        marketplaceServer.reloadResources()
    }
}
