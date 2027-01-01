import Foundation
import HADashboardUIKit

/// Signs the Marketplace in at GitHub (`connect-github.ts`): the server starts a config flow, and
/// the flow's sheet goes on with it. What needs it goes on once it is done.
@MainActor
final class MarketplaceGitHubConnection<Host: DashboardMarketplaceHost>: ObservableObject {
    @Published var flow: DataEntryFlowStart?
    @Published var question: IntegrationConfirmation?
    @Published var notice: MarketplaceNotice?

    private let model: DashboardMarketplaceModel<Host>
    private var completion: ((_ isConnected: Bool) async -> Void)?

    init(model: DashboardMarketplaceModel<Host>) {
        self.model = model
    }

    /// - Parameter completion: told whether GitHub is connected, once the sheet is gone.
    func connect(
        strings: DashboardMarketplaceStrings,
        then completion: @escaping (_ isConnected: Bool) async -> Void = { _ in }
    ) async {
        switch await model.host.marketplace(.connectGitHub) {
        case let .success(answer):
            guard let flowId = MarketplaceServerRequest.flowId(from: answer) else {
                notice = MarketplaceNotice(title: strings.dialogErrorTitle, text: strings.commonUnknownError)
                await completion(false)
                return
            }
            self.completion = completion
            flow = .resume(type: .configFlow, flowId: flowId, handler: MarketplaceEntryStanding.domain)
        case let .failure(error):
            notice = MarketplaceNotice(title: strings.dialogErrorTitle, text: strings.text(of: error))
            await completion(false)
        }
    }

    /// The sheet is gone. A flow left before it was done was stopped by the sheet.
    func finish(_ step: DataEntryFlowStep?) {
        let completion = completion
        self.completion = nil
        Task {
            if step != nil {
                await model.readInfo()
            }
            await completion?(step != nil && model.info?.isGitHubConnected == true)
        }
    }

    /// Offers to connect after GitHub turned the server away for asking too often: signed in, it
    /// may ask more.
    ///
    /// - Parameter completion: told whether GitHub is connected, for what was turned away to be asked again.
    func offerAfterRateLimit(
        strings: DashboardMarketplaceStrings,
        then completion: @escaping (_ isConnected: Bool) async -> Void = { _ in }
    ) {
        question = IntegrationConfirmation(
            title: strings.githubRateLimitedTitle,
            text: strings.githubRateLimited,
            confirm: strings.githubConnect,
            dismiss: strings.close,
            isDestructive: false
        ) { [weak self] in
            await self?.connect(strings: strings, then: completion)
        }
    }

    /// Whether an error has a way out here, which is then offered.
    func handles(_ error: MarketplaceServerError, strings: DashboardMarketplaceStrings) async -> Bool {
        switch error.code {
        case .gitHubRateLimited:
            offerAfterRateLimit(strings: strings)
            return true
        case .gitHubNotConnected:
            await connect(strings: strings)
            return true
        case .notLoaded, .warningNotAccepted, .unknown:
            return false
        }
    }
}
