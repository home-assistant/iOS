import Foundation
import HADashboardUIKit

/// What can be done with a repository, from its page and from the lists, with what it asks and
/// tells on the way (`ha-marketplace-repository-overflow-menu`). A page owns one, outside its
/// menus: a menu's content is gone as soon as it closes, and with it anything it would present.
@MainActor
final class MarketplaceActions<Host: DashboardMarketplaceHost>: ObservableObject {
    @Published var notice: MarketplaceNotice?
    @Published var question: IntegrationConfirmation? {
        didSet {
            if question == nil, oldValue != nil {
                presentNextLater()
            }
        }
    }

    @Published var sheet: MarketplaceSheet?
    /// The flow that sets an installed integration up, or the Marketplace's own options.
    @Published var flow: DataEntryFlowStart?
    @Published var isRestarting = false
    /// The address to push.
    @Published var path: String?
    /// Whether the selected repositories are being checked before they are uninstalled.
    @Published private(set) var isChecking = false

    let model: DashboardMarketplaceModel<Host>
    let gitHub: MarketplaceGitHubConnection<Host>
    var strings = DashboardMarketplaceStrings()
    /// The repository whose page this is on, which needs no opening.
    var shownRepositoryId: String?
    /// Told once the server changed a repository, or an integration was set up.
    var onChange: () async -> Void = {}
    /// Told once a repository was uninstalled.
    var onUninstall: () -> Void = {}

    /// The integration the flow sets up.
    private var settingUp: String?
    /// What waits for the sheet, the question or the flow before it to be gone: nothing can be presented over
    /// one. Two installations can be done while a third is looked at.
    private var waiting: [() -> Void] = []
    private var isSheetUp = false

    var host: Host { model.host }

    init(model: DashboardMarketplaceModel<Host>) {
        self.model = model
        self.gitHub = MarketplaceGitHubConnection(model: model)
    }

    // MARK: - Telling

    /// Tells what went wrong, or offers to connect GitHub where that helps.
    func report(_ error: MarketplaceServerError) {
        guard error.code != .gitHubRateLimited else {
            gitHub.offerAfterRateLimit(strings: strings)
            return
        }
        report(strings.text(of: error))
    }

    func report(_ message: String?) {
        notice = MarketplaceNotice(title: strings.dialogErrorTitle, text: message ?? strings.commonUnknownError)
    }

    // MARK: - Going somewhere

    func open(_ route: MarketplaceRoute) {
        path = route.address
    }

    func openIntegration(_ domain: String) {
        path = "/config/integrations/integration/\(domain)"
    }

    // MARK: - Installing

    /// Opens the install sheet; an update of something with an `update` entity goes through that
    /// one's details instead (`_update` of `ha-marketplace-repository-dashboard.ts`).
    func update(_ details: MarketplaceRepositoryDetails) {
        if let entityId = details.updateEntityId {
            host.context.perform(.moreInfo(entityId: entityId))
        } else {
            install(details.repository)
        }
    }

    func install(_ repository: MarketplaceRepository, reinstalls: Bool = false, choosesVersion: Bool = false) {
        show(.install(MarketplaceInstallRequest(
            repository: repository,
            reinstalls: reinstalls,
            choosesVersion: choosesVersion
        )))
    }

    /// An installation is done: closes its sheet, if it is still up, and does what is left to do.
    func finish(_ request: MarketplaceInstallRequest, followUp: MarketplaceInstallFollowUp) {
        let next: () -> Void = { [weak self] in
            self?.start(followUp, repository: request.repository)
        }
        waiting.append(next)
        if sheet == .install(request) {
            sheet = nil
        } else {
            presentNext()
        }
        Task { await onChange() }
    }

    private func start(_ followUp: MarketplaceInstallFollowUp, repository: MarketplaceRepository) {
        switch followUp {
        case .reload:
            guard host.reloadsMarketplaceResources else {
                return
            }
            question = IntegrationConfirmation(
                title: strings.commonReload,
                text: strings.dialogReloadDescription + "\n" + strings.dialogReloadConfirm,
                confirm: strings.commonReload,
                isDestructive: false
            ) { [weak self] in
                self?.host.reloadMarketplaceResources()
            }
        case let .setUp(domain):
            setUp(domain)
        case .readDocumentation:
            question = IntegrationConfirmation(
                title: strings.dialogInstallInstalledTitle(repository.name),
                text: strings.dialogInstallInstalledWithoutSetUp(repository.name),
                confirm: strings.dialogInstallViewDocumentation,
                dismiss: strings.close,
                isDestructive: false
            ) { [weak self] in
                guard let self, shownRepositoryId != repository.id else {
                    return
                }
                open(.repository(id: repository.id))
            }
        case .none:
            break
        }
    }

    func setUp(_ domain: String) {
        settingUp = domain
        flow = .config(handler: domain)
    }

    /// The flow's sheet is gone. An integration that was set up opens (`navigateToResult`).
    func finishFlow(_ step: DataEntryFlowStep?) {
        defer {
            settingUp = nil
            presentNextLater()
        }
        guard step?.type == .createEntry, let domain = settingUp else {
            return
        }
        openIntegration(domain)
        Task { await onChange() }
    }

    func restart() {
        if offersDashboardRestartDialog(host) {
            isRestarting = true
        } else {
            host.presentUnavailable(strings.repositoryNextStepRestartButton)
        }
    }

    // MARK: - Uninstalling

    /// Asks before uninstalling a repository. The integration's config entries have to go first,
    /// so with any, that is asked instead (`uninstallRepository`).
    func uninstall(_ repository: MarketplaceRepository) async {
        if let domain = repository.integrationDomain {
            switch await host.marketplaceConfigEntries() {
            case let .success(entries):
                let entries = entries.filter { $0.domain == domain }
                guard entries.isEmpty else {
                    show(.inUse(MarketplaceInUse(repository: repository, entries: entries)))
                    return
                }
            case let .failure(error):
                report(error.message)
                return
            }
        }
        question = IntegrationConfirmation(
            title: strings.dialogUninstallTitle(repository.name),
            text: strings.dialogUninstallMessage,
            confirm: strings.commonUninstall
        ) { [weak self] in
            await self?.remove(repository, entryIds: [])
        }
    }

    /// Deletes the integration's config entries, then uninstalls it, once the sheet that asked is gone.
    func deleteAndUninstall(_ use: MarketplaceInUse) {
        waiting.append { [weak self] in
            Task { await self?.remove(use.repository, entryIds: use.entries.map(\.entryId)) }
        }
        sheet = nil
    }

    private func remove(_ repository: MarketplaceRepository, entryIds: [String]) async {
        for entryId in entryIds {
            if let error = await host.deleteMarketplaceConfigEntry(entryId) {
                report(error.message)
                return
            }
        }
        switch await model.change(.uninstall(id: repository.id)) {
        case .success:
            onUninstall()
            await onChange()
        case let .failure(error):
            report(error)
        }
    }

    /// Asks before uninstalling several repositories, their config entries with them.
    ///
    /// - Parameter onStart: told once they are being uninstalled.
    func uninstall(_ repositories: [MarketplaceRepository], onStart: @escaping () -> Void) async {
        guard !repositories.isEmpty, !isChecking else {
            return
        }
        isChecking = true
        let answer = await host.marketplaceConfigEntries()
        isChecking = false
        switch answer {
        case let .success(entries):
            let uninstall = MarketplaceUninstall(repositories, entries: entries)
            question = IntegrationConfirmation(
                title: strings.dialogUninstallSelectedTitle,
                text: uninstall.inUseCount > 0
                    ? strings.dialogUninstallSelectedInUse(uninstall.count, uninstall.inUseCount)
                    : strings.dialogUninstallSelected(uninstall.count),
                confirm: strings.commonUninstall
            ) { [weak self] in
                onStart()
                await self?.remove(uninstall)
            }
        case let .failure(error):
            notice = MarketplaceNotice(
                title: strings.dialogUninstallCheckFailedTitle,
                text: [strings.dialogUninstallCheckFailed, error.message].compactMap { $0 }.joined(separator: "\n")
            )
        }
    }

    private func remove(_ uninstall: MarketplaceUninstall) async {
        // One integration does not wait for another; what shares one goes in turn.
        let failures = await withTaskGroup(of: (Int, [String]).self) { group in
            for (index, unit) in uninstall.units.enumerated() {
                group.addTask { @MainActor in
                    await (index, self.remove(unit))
                }
            }
            return await group.reduce(into: []) { $0.append($1) }.sorted { $0.0 < $1.0 }.flatMap(\.1)
        }
        await model.readRepositories()
        if !failures.isEmpty {
            notice = MarketplaceNotice(
                title: strings.dialogUninstallFailedTitle,
                text: ([strings.dialogUninstallFailed] + failures).joined(separator: "\n")
            )
        }
    }

    /// What went wrong, a line for each repository that is still there.
    private func remove(_ unit: MarketplaceUninstall.Unit) async -> [String] {
        for entryId in unit.entryIds {
            if let error = await host.deleteMarketplaceConfigEntry(entryId) {
                return unit.repositories.map { "\($0.name): \(error.message ?? strings.commonUnknownError)" }
            }
        }
        var failures: [String] = []
        for repository in unit.repositories {
            if case let .failure(error) = await host.marketplace(.uninstall(id: repository.id)) {
                failures.append("\(repository.name): \(strings.text(of: error))")
            }
        }
        return failures
    }

    // MARK: - The rest of the menu

    /// Reads a repository from GitHub again.
    func refresh(_ repository: MarketplaceRepository) async {
        await send(.refresh(id: repository.id))
    }

    func dismissNew(_ repository: MarketplaceRepository) async {
        await send(.dismissNewRepository(id: repository.id))
    }

    /// Asks before no repository counts as new any more.
    func dismissAllNew(count: Int) {
        question = IntegrationConfirmation(
            title: strings.dialogDismissNewTitle,
            text: strings.dialogDismissNewText(count),
            confirm: strings.dialogDismissNewConfirm,
            isDestructive: false
        ) { [weak self] in
            guard let self else {
                return
            }
            await send(.dismissNew(types: model.types))
        }
    }

    /// Asks before a custom repository goes off the list.
    func remove(_ repository: MarketplaceRepository) {
        question = IntegrationConfirmation(
            title: strings.customRepositoriesRemoveTitle(repository.name),
            text: strings.customRepositoriesRemoveText,
            confirm: strings.remove
        ) { [weak self] in
            await self?.send(.remove(id: repository.id))
        }
    }

    /// Asks before several custom repositories go off the list.
    ///
    /// - Parameter onStart: told once they are being removed.
    func remove(_ repositories: [MarketplaceRepository], onStart: @escaping () -> Void) {
        guard !repositories.isEmpty else {
            return
        }
        question = IntegrationConfirmation(
            title: strings.customRepositoriesRemoveSelectedTitle,
            text: strings.customRepositoriesRemoveSelectedText(repositories.count),
            confirm: strings.remove
        ) { [weak self] in
            onStart()
            await self?.removeSelected(repositories)
        }
    }

    private func removeSelected(_ repositories: [MarketplaceRepository]) async {
        var failures: [String] = []
        for repository in repositories {
            if case let .failure(error) = await host.marketplace(.remove(id: repository.id)) {
                failures.append("\(repository.name): \(strings.text(of: error))")
            }
        }
        await model.readRepositories()
        if !failures.isEmpty {
            notice = MarketplaceNotice(
                title: strings.customRepositoriesRemoveFailedTitle,
                text: ([strings.customRepositoriesRemoveFailed] + failures).joined(separator: "\n")
            )
        }
    }

    private func send(_ request: MarketplaceServerRequest) async {
        switch await model.change(request) {
        case .success:
            await onChange()
        case let .failure(error):
            report(error)
        }
    }

    /// Opens the options of the Marketplace itself: where it downloads from.
    func openDownloadSource() async {
        switch await host.marketplaceConfigEntries() {
        case let .success(entries):
            guard let entry = entries.first(where: { $0.domain == MarketplaceEntryStanding.domain }) else {
                report(strings.notLoaded)
                return
            }
            flow = .options(entryId: entry.entryId, domain: entry.domain)
        case let .failure(error):
            report(error.message)
        }
    }

    // MARK: - The sheet

    private func show(_ sheet: MarketplaceSheet) {
        isSheetUp = true
        self.sheet = sheet
    }

    func sheetIsGone() {
        isSheetUp = false
        presentNext()
    }

    /// Goes on with what waited, one after the other: what presents something holds up the rest.
    private func presentNext() {
        while !waiting.isEmpty, !isSheetUp, question == nil, flow == nil {
            waiting.removeFirst()()
        }
    }

    /// The same, once what was up is off the screen.
    private func presentNextLater() {
        guard !waiting.isEmpty else {
            return
        }
        Task {
            try? await Task.sleep(for: .milliseconds(400))
            presentNext()
        }
    }
}
