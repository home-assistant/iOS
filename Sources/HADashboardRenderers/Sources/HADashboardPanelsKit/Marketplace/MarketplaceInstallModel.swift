import Foundation
import HADashboardUIKit

/// Installs a version of a repository (`dialog-marketplace-install.ts`): reads what the sheet has to
/// warn of, the versions to choose from, and sends it once everything was accepted.
@MainActor
final class MarketplaceInstallModel<Host: DashboardMarketplaceHost>: ObservableObject {
    /// What is about to be installed, once the repository was read.
    @Published var plan: MarketplaceInstallPlan?
    @Published private(set) var releases: [MarketplaceRelease]?
    @Published private(set) var isReleasesFailure = false
    @Published private(set) var isInstalling = false
    /// How much is done, `0...1`; `nil` until the server tells its first step.
    @Published private(set) var progress: Double?
    @Published private(set) var error: String?

    let request: MarketplaceInstallRequest
    let actions: MarketplaceActions<Host>
    /// Its own: the page's would present under the sheet.
    let gitHub: MarketplaceGitHubConnection<Host>
    /// Whether the sheet is up. Closing it does not stop an installation.
    var isShown = true

    private var model: DashboardMarketplaceModel<Host> { actions.model }
    private var strings: DashboardMarketplaceStrings { actions.strings }

    init(request: MarketplaceInstallRequest, actions: MarketplaceActions<Host>) {
        self.request = request
        self.actions = actions
        self.gitHub = MarketplaceGitHubConnection(model: actions.model)
    }

    var canInstall: Bool {
        !isInstalling && plan?.canInstall == true
    }

    /// What to write by hand for a card, where the server does not keep resources.
    var resource: MarketplaceResource? {
        plan?.resource(mode: model.info?.resourceMode ?? .storage)
    }

    func load() async {
        guard plan == nil else {
            return
        }
        error = nil
        switch await model.host.marketplace(.repository(id: request.repository.id)) {
        case let .success(answer):
            guard let details = MarketplaceRepositoryDetails(value: answer) else {
                error = strings.dashboardRepositoryNotFound
                return
            }
            let plan = MarketplaceInstallPlan(
                details,
                reinstalls: request.reinstalls,
                choosesVersion: request.choosesVersion
            )
            self.plan = plan
            if plan.isChoosingVersion {
                await loadReleases()
            }
        case let .failure(error):
            if error.code == .gitHubRateLimited {
                gitHub.offerAfterRateLimit(strings: strings) { [weak self] isConnected in
                    if isConnected {
                        await self?.load()
                    }
                }
                self.error = strings.githubRateLimited
            } else {
                self.error = strings.text(of: error)
            }
        }
    }

    func loadReleases() async {
        isReleasesFailure = false
        switch await model.host.marketplace(.releases(id: request.repository.id)) {
        case let .success(answer):
            releases = MarketplaceRelease.list(from: answer)
        case let .failure(error):
            // Told next to the versions, with a retry, not a second time above them.
            isReleasesFailure = true
            if error.code == .gitHubRateLimited {
                gitHub.offerAfterRateLimit(strings: strings) { [weak self] isConnected in
                    if isConnected {
                        await self?.loadReleases()
                    }
                }
            }
        }
    }

    /// Installs what was planned. It goes on when the sheet is closed.
    func install() async {
        guard let plan, plan.canInstall, !isInstalling else {
            return
        }
        guard model.installing.insert(plan.repository.id).inserted else {
            error = strings.dialogInstallAlreadyInstalling
            return
        }
        isInstalling = true
        progress = nil
        error = nil
        // Subscribed before it starts, or its first steps are missed.
        let steps = model.host.marketplaceEvents(.installProgress)
        let following = Task { [weak self] in
            for await message in steps {
                self?.follow(message, of: plan.repository)
            }
        }
        let answer = await model.change(plan.request)
        following.cancel()
        model.installing.remove(plan.repository.id)
        isInstalling = false
        switch answer {
        case .success:
            await actions.finish(request, followUp: followUp(of: plan.repository))
        case let .failure(error):
            show(error)
        }
    }

    private func follow(_ message: HADashboardValue, of repository: MarketplaceRepository) {
        guard let step = MarketplaceInstallProgress(value: message), step.fullName == repository.fullName,
              let percentage = step.percentage else {
            return
        }
        progress = min(max(percentage / 100, 0), 1)
    }

    private func followUp(of repository: MarketplaceRepository) async -> MarketplaceInstallFollowUp {
        var installed: MarketplaceRepository?
        if MarketplaceInstallFollowUp.needsDetails(of: repository) {
            // Without an answer, setting it up is still offered on its page.
            installed = await (try? model.host.marketplace(.repository(id: repository.id)).get())
                .flatMap(MarketplaceRepositoryDetails.init(value:))?.repository
        }
        return MarketplaceInstallFollowUp(before: repository, installed: installed)
    }

    private func show(_ error: MarketplaceServerError) {
        guard isShown else {
            actions.report(error)
            return
        }
        guard error.code != .gitHubRateLimited else {
            gitHub.offerAfterRateLimit(strings: strings)
            return
        }
        self.error = error.text(translate: strings.translatedError) ?? strings.dialogInstallInstallFailed
    }
}
