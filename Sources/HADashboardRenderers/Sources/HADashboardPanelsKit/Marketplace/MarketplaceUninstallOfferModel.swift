import Foundation
import HADashboardUIKit

/// Offers to uninstall an integration of the Marketplace once its last config entry is deleted: its
/// files are all that is left of it (`offer-marketplace-uninstall.ts`).
@MainActor
final class MarketplaceUninstallOfferModel<Host: DashboardMarketplaceHost>: ObservableObject {
    @Published var question: IntegrationConfirmation?
    @Published var error: String?

    private let host: Host

    init(host: Host) {
        self.host = host
    }

    /// Asks when there is something to offer. What goes wrong until then is not told: the entry
    /// itself is deleted already.
    func offer(domain: String, strings: DashboardMarketplaceStrings) async {
        guard host.runsMarketplace,
              case let .success(entries) = await host.marketplaceConfigEntries(),
              !entries.contains(where: { $0.domain == domain }),
              case let .success(answer) = await host.marketplace(.repositories),
              let repository = MarketplaceUninstall.leftover(
                  of: domain,
                  in: MarketplaceRepository.list(from: answer),
                  entries: entries
              ) else {
            return
        }
        question = IntegrationConfirmation(
            title: strings.offerUninstallTitle(repository.name),
            text: strings.offerUninstallText(repository.name),
            confirm: strings.offerUninstallConfirm,
            dismiss: strings.offerUninstallDismiss
        ) { [weak self] in
            await self?.uninstall(repository, strings: strings)
        }
    }

    private func uninstall(_ repository: MarketplaceRepository, strings: DashboardMarketplaceStrings) async {
        if case let .failure(failure) = await host.marketplace(.uninstall(id: repository.id)) {
            error = failure.text(translate: strings.translatedError) ?? strings.offerUninstallFailed
        }
    }
}
