import Combine
import Foundation
import HADashboardUIKit

/// What every Marketplace page reads of a server: how its integration stands, the Marketplace's
/// own state and the repositories it lists, followed while a page is up (the panel's shell,
/// `ha-panel-marketplace`).
///
/// One for a server, shared by the pages pushed over one another (``shared(for:)``).
@MainActor
final class DashboardMarketplaceModel<Host: DashboardMarketplaceHost>: ObservableObject {
    @Published private(set) var standing = MarketplaceEntryStanding()
    @Published private(set) var info: MarketplaceInfo?
    /// The repositories, an update the user skipped no longer told as one.
    @Published private(set) var repositories: [MarketplaceRepository]? {
        didSet { revision += 1 }
    }

    /// Counts the changes of ``repositories``: comparing thousands of them says the same and takes longer.
    private(set) var revision = 0
    /// Why there is nothing to show; not told while there is.
    @Published private(set) var error: MarketplaceServerError?

    let host: Host
    /// The repositories being installed, which goes on when the sheet that started it is closed.
    var installing: Set<String> = []
    private var listed: [MarketplaceRepository] = []
    private var devices: HADashboardValue = .null
    /// The `update` entities of the repositories, while any has an update, and the repositories whose update
    /// they say was skipped.
    private var updateEntities: [String: DashboardEntityRegistryEntry] = [:]
    private var skipped: Set<String> = []
    private var listeners = 0
    private var following: [Task<Void, Never>] = []
    private var changes: [Task<Void, Never>] = []
    private var infoRequest = 0
    private var listReading: Task<Void, Never>?
    private var isListOutdated = false
    /// Waits for more messages that the list changed.
    private var gathering: Task<Void, Never>?

    init(host: Host) {
        self.host = host
    }

    static func shared(for host: Host) -> DashboardMarketplaceModel {
        DashboardMarketplaceModels.model(for: host) { DashboardMarketplaceModel(host: host) }
    }

    // MARK: - What the pages ask

    /// Whether there is a Marketplace to show.
    var isLoaded: Bool {
        info != nil && repositories != nil
    }

    func repository(id: String) -> MarketplaceRepository? {
        repositories?.first { $0.id == id }
    }

    /// The categories that can be installed, narrowed to those the pages have words for.
    var types: [MarketplaceRepositoryType] {
        info?.categories.filter { $0 != .unknown } ?? []
    }

    // MARK: - Reading

    func reload() async {
        let info = Task { await readInfo() }
        // Before the list, whose filters they name.
        await host.loadMarketplaceWords()
        await readRepositories()
        await info.value
    }

    func readInfo() async {
        infoRequest += 1
        let request = infoRequest
        let answer = await host.marketplace(.info)
        // Only the newest answer counts: an older one says what was before a change.
        guard request == infoRequest else {
            return
        }
        switch answer {
        case let .success(value):
            info = MarketplaceInfo(value: value)
            clearErrorOnceLoaded()
        case let .failure(error):
            show(error)
        }
    }

    /// Reads the list again. Asked while it is being read, it is read once more after that, and
    /// not once for every asking: the server tells each repository it changed.
    func readRepositories() async {
        if let listReading {
            isListOutdated = true
            await listReading.value
            return
        }
        let reading = Task {
            repeat {
                isListOutdated = false
                await readList()
            } while isListOutdated
            listReading = nil
        }
        listReading = reading
        await reading.value
    }

    private func readList() async {
        switch await host.marketplace(.repositories) {
        case let .success(value):
            // The catalog has thousands.
            listed = await Task.detached(priority: .userInitiated) { MarketplaceRepository.list(from: value) }.value
            if listed.contains(where: \.hasUpdate) {
                devices = await (try? host.config(.devices).get()) ?? devices
                updateEntities = host.context.hass.entities.filter {
                    $0.value.platform == MarketplaceEntryStanding.domain && $0.key.hasPrefix("update.")
                }
            } else {
                updateEntities = [:]
            }
            showList()
            clearErrorOnceLoaded()
        case let .failure(error):
            show(error)
        }
    }

    private func show(_ error: MarketplaceServerError) {
        // The integration says when it is loaded; what is shown is kept over what went wrong since.
        guard error.code != .notLoaded, !isLoaded else {
            return
        }
        self.error = error
    }

    private func clearErrorOnceLoaded() {
        if isLoaded {
            error = nil
        }
    }

    /// Shows the list with the updates the user skipped, which their update entities know.
    private func showList() {
        skipped = skippedUpdates()
        let shown = skipped.isEmpty ? listed : listed.applyingSkippedUpdates(skipped)
        if repositories != shown {
            repositories = shown
        }
    }

    private func skippedUpdates() -> Set<String> {
        let states = host.context.states
        return MarketplaceSkippedUpdates.repositoryIds(
            entityDevices: updateEntities.compactMapValues(\.deviceId),
            platforms: updateEntities.compactMapValues(\.platform),
            devices: devices
        ) { entityId in
            states.entity(entityId).map { $0.attributes.dictionary.mapValues { HADashboardValue(any: $0) } }
        }
    }

    // MARK: - Changing

    /// Accepts the warning for this server. What went wrong; `nil` once it is accepted.
    func acceptWarning() async -> MarketplaceServerError? {
        switch await host.marketplace(.acceptWarning) {
        case .success:
            await readInfo()
            return nil
        case let .failure(error):
            return error
        }
    }

    /// Sends a change, then reads the list it changed. The server's answer, or what went wrong.
    func change(_ request: MarketplaceServerRequest) async -> Result<HADashboardValue, MarketplaceServerError> {
        let answer = await host.marketplace(request)
        if case .success = answer {
            await readRepositories()
        }
        return answer
    }

    // MARK: - Following

    /// Follows the Marketplace until the task it is called in is cancelled, with the other pages
    /// that do.
    func listen() async {
        listeners += 1
        if listeners == 1 {
            start()
        }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(3600))
        }
        listeners -= 1
        if listeners == 0 {
            stop()
        }
    }

    private func start() {
        following = [
            Task { await followEntry() },
            Task { await followResources() },
            Task { await followStates() },
        ]
    }

    private func stop() {
        (following + changes).forEach { $0.cancel() }
        following = []
        changes = []
    }

    private func followEntry() async {
        var hasHeard = false
        for await message in host.marketplaceEvents(.configEntries) {
            hasHeard = true
            var standing = standing
            let reads = standing.apply(message)
            if standing != self.standing {
                self.standing = standing
            }
            if standing.isRemoved {
                changes.forEach { $0.cancel() }
                info = nil
                repositories = nil
            } else if reads {
                connect()
            }
        }
        if !hasHeard, !Task.isCancelled {
            // A server that does not say how its integration stands is asked all the same.
            connect()
        }
    }

    private func connect() {
        changes.forEach { $0.cancel() }
        changes = MarketplaceServerSubscription.changes.map { subscription in
            Task { await follow(subscription) }
        } + [Task { await reload() }]
    }

    private func follow(_ subscription: MarketplaceServerSubscription) async {
        for await _ in host.marketplaceEvents(subscription) {
            switch subscription.refreshed {
            case .info: await readInfo()
            case .repositories: readRepositoriesSoon()
            default: break
            }
        }
    }

    /// Reads the list for every message of the next moment at once. An installation alone makes several, and the
    /// catalog has thousands of repositories.
    private func readRepositoriesSoon() {
        guard gathering == nil else {
            return
        }
        gathering = Task {
            try? await Task.sleep(for: .milliseconds(200))
            gathering = nil
            await readRepositories()
        }
    }

    /// How dashboards take their resources can change while a page is up.
    private func followResources() async {
        for await _ in host.events(ofType: "lovelace_updated") where isLoaded {
            await readInfo()
        }
    }

    private func followStates() async {
        for await _ in host.context.states.$revision.values where repositories != nil && !updateEntities.isEmpty {
            // Other entities change all the time, and the catalog has thousands of repositories.
            if skippedUpdates() != skipped {
                showList()
            }
        }
    }
}
