import Foundation
import HADashboardUIKit

/// What the page of a repository reads, adds and changes
/// (`ha-marketplace-repository-dashboard.ts`).
@MainActor
final class MarketplaceRepositoryModel<Host: DashboardMarketplaceHost>: ObservableObject {
    /// The repository as the server answered.
    @Published private(set) var details: MarketplaceRepositoryDetails?
    /// Why there is no repository to show.
    @Published private(set) var error: String?
    /// Why the repository shown could not be read again.
    @Published private(set) var refreshError: String?
    /// How many config entries the installed integration has, once that is known.
    @Published private(set) var entryCount: Int?
    @Published var question: IntegrationConfirmation?

    let model: DashboardMarketplaceModel<Host>
    let actions: MarketplaceActions<Host>
    private let source: MarketplaceRepositorySource
    /// How the list last had the repository.
    private var listed: MarketplaceRepository?
    private var request = 0
    private var isSettingPreReleases = false

    private var strings: DashboardMarketplaceStrings { actions.strings }

    init(model: DashboardMarketplaceModel<Host>, source: MarketplaceRepositorySource) {
        self.model = model
        self.source = source
        self.actions = MarketplaceActions(model: model)
        actions.onChange = { [weak self] in
            await self?.refresh()
        }
    }

    // MARK: - What the page shows

    /// The repository, an update the user skipped told as one: the list knows, its update entity does.
    var shown: MarketplaceRepositoryDetails? {
        guard var details else {
            return nil
        }
        if model.repository(id: details.id)?.isUpdateSkipped == true,
           let repository = [details.repository].applyingSkippedUpdates([details.id]).first {
            details.repository = repository
        }
        return details
    }

    var nextStep: MarketplaceNextStep? {
        shown.flatMap {
            MarketplaceNextStep($0.repository, entries: entryCount, resourceMode: model.info?.resourceMode ?? .storage)
        }
    }

    // MARK: - Reading

    func load() async {
        guard details == nil, error == nil else {
            return
        }
        switch source {
        case let .id(id):
            await fetch(id)
        case let .link(fullName, type):
            await follow(fullName: fullName, type: type)
        case .none:
            error = strings.dashboardRepositoryNotFound
        }
    }

    func retry() async {
        error = nil
        await load()
    }

    /// Reads the repository again: the list does not carry what only this page shows.
    func refresh() async {
        if let details {
            await fetch(details.id)
        }
    }

    /// Reads the repository again when the list has a change to it.
    func listChanged() async {
        guard let details else {
            return
        }
        let previous = listed
        listed = model.repository(id: details.id)
        if previous != nil, previous != listed {
            await fetch(details.id, isQuiet: true)
        }
    }

    /// - Parameter isQuiet: whether nobody asked, so that nothing may be offered over the page.
    private func fetch(_ id: String, isQuiet: Bool = false) async {
        self.request += 1
        let request = request
        let answer = await model.host.marketplace(.repository(id: id))
        // Only the newest answer counts.
        guard request == self.request else {
            return
        }
        switch answer {
        case let .success(value):
            guard let details = MarketplaceRepositoryDetails(value: value) else {
                show(strings.commonUnknownError, id: id)
                return
            }
            self.details = details
            error = nil
            refreshError = nil
            actions.shownRepositoryId = details.id
            listed = model.repository(id: details.id)
            await countEntries(of: details.repository, request: request)
        case let .failure(error):
            if error.code == .gitHubRateLimited {
                if !isQuiet {
                    actions.gitHub.offerAfterRateLimit(strings: strings)
                }
                show(strings.githubRateLimited, id: id)
            } else {
                show(strings.text(of: error), id: id)
            }
        }
    }

    private func show(_ message: String, id: String) {
        if details?.id == id {
            refreshError = message
        } else {
            error = message
        }
    }

    private func countEntries(of repository: MarketplaceRepository, request: Int) async {
        guard repository.type == .integration, repository.isInstalled, let domain = repository.domain else {
            entryCount = nil
            return
        }
        // Counted as none when it cannot be read: setting it up tells when it is already.
        let entries = await (try? model.host.marketplaceConfigEntries().get()) ?? []
        if request == self.request {
            entryCount = entries.filter { $0.domain == domain }.count
        }
    }

    // MARK: - A My link

    private func follow(fullName: String, type: MarketplaceRepositoryType?) async {
        if let known = MarketplaceRepository.named(fullName, in: model.repositories ?? []) {
            await fetch(known.id)
            return
        }
        error = strings.myRepositoryNotFound(fullName)
        guard let type, type != .unknown else {
            return
        }
        guard model.info?.isGitHubConnected == true else {
            await connect(toAdd: fullName)
            return
        }
        question = IntegrationConfirmation(
            title: strings.myAddRepositoryTitle,
            text: strings.myAddRepositoryDescription(fullName),
            confirm: strings.add,
            isDestructive: false
        ) { [weak self] in
            await self?.add(fullName, type: type)
        }
    }

    private func add(_ fullName: String, type: MarketplaceRepositoryType) async {
        error = nil
        switch await model.change(.add(address: fullName, type: type)) {
        case .success:
            if let added = MarketplaceRepository.named(fullName, in: model.repositories ?? []) {
                await fetch(added.id)
            } else {
                error = strings.myRepositoryNotFound(fullName)
            }
        case let .failure(error):
            switch error.code {
            case .warningNotAccepted:
                // The panel shows the warning instead, and this page again once it is accepted.
                await model.readInfo()
                self.error = strings.text(of: error)
            case .gitHubNotConnected:
                await connect(toAdd: fullName)
            case .gitHubRateLimited, .notLoaded, .unknown:
                self.error = strings.text(of: error)
            }
        }
    }

    private func connect(toAdd fullName: String) async {
        error = strings.githubAddRepositoryNeedsGitHub(fullName)
        await actions.gitHub.connect(strings: strings) { [weak self] isConnected in
            if isConnected {
                await self?.retry()
            }
        }
    }

    // MARK: - Pre-releases

    /// Has pre-releases count as updates, once that is confirmed, or no longer.
    func includePreReleases(_ isIncluded: Bool) {
        guard isIncluded, let details else {
            Task { await setPreReleases(isIncluded) }
            return
        }
        question = IntegrationConfirmation(
            title: strings.dialogIncludePreReleasesTitle(details.repository.name),
            text: strings.dialogIncludePreReleasesText,
            confirm: strings.dialogIncludePreReleasesConfirm,
            isDestructive: false
        ) { [weak self] in
            await self?.setPreReleases(true)
        }
    }

    /// Shown at once; the server reads the repository from GitHub before it answers.
    func setPreReleases(_ isIncluded: Bool) async {
        guard !isSettingPreReleases, let id = details?.id else {
            return
        }
        isSettingPreReleases = true
        details?.includesPreReleases = isIncluded
        let answer = await model.host.marketplace(.setPreReleases(id: id, isIncluded: isIncluded))
        isSettingPreReleases = false
        switch answer {
        case .success:
            await fetch(id)
        case let .failure(error):
            details?.includesPreReleases = !isIncluded
            actions.report(error)
        }
    }
}
