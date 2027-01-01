import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the Marketplace's pages: what they read, change and follow goes to its server.
extension NativeHomeViewModel: DashboardMarketplaceHost {
    /// The pages are an administrator's, on a server that runs the Marketplace: nothing of theirs is sent
    /// for anybody else.
    func marketplace(_ request: MarketplaceServerRequest) async -> Result<HADashboardValue, MarketplaceServerError> {
        guard hasMarketplace else {
            return .failure(MarketplaceServerError(code: .notLoaded))
        }
        return await serverClient.marketplace(request)
    }

    /// What the server calls the integrations' categories and the ways they connect. The words stay as they
    /// are when it does not answer.
    func loadMarketplaceWords() async {
        async let categories = marketplaceWords(.integrationCategory)
        async let connectivity = marketplaceWords(.integrationConnectivity)
        await NativeHomeWords.nameMarketplaceFilters(in: categories.merging(connectivity) { category, _ in category })
    }

    private func marketplaceWords(_ category: FrontendTranslationCategory) async -> [String: String] {
        guard case let .success(answer) = await dataEntryFlow(
            .translations(category: category, integrations: ["homeassistant"])
        ) else {
            return [:]
        }
        return (answer["resources"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
    }

    func marketplaceEvents(_ subscription: MarketplaceServerSubscription) -> AsyncStream<HADashboardValue> {
        guard hasMarketplace else {
            return AsyncStream { $0.finish() }
        }
        return serverClient.marketplaceEvents(subscription)
    }
}
