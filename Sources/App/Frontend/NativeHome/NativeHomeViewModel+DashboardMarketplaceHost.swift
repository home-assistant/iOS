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

    /// What the server calls the integrations' categories and the ways they connect, and what the Marketplace
    /// says when it refuses something. What it does not answer for keeps the words it had.
    func loadMarketplaceWords() async {
        async let categories = marketplaceWords(.integrationCategory, of: "homeassistant")
        async let connectivity = marketplaceWords(.integrationConnectivity, of: "homeassistant")
        async let refusals = marketplaceWords(.exceptions, of: MarketplaceEntryStanding.domain)
        var answers: [FrontendTranslationCategory: [String: String]] = [:]
        answers[.integrationCategory] = await categories
        answers[.integrationConnectivity] = await connectivity
        answers[.exceptions] = await refusals
        if marketplaceWords.name(answers) {
            // The pages are given the words by what surrounds them, which follows the view model.
            objectWillChange.send()
        }
    }

    /// `nil` when the server did not answer.
    private func marketplaceWords(
        _ category: FrontendTranslationCategory,
        of integration: String
    ) async -> [String: String]? {
        guard case let .success(answer) = await dataEntryFlow(
            .translations(category: category, integrations: [integration])
        ) else {
            return nil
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
