import Foundation
import HADashboardUIKit

/// A stand-in for a server that runs the Marketplace, for previews and tests: a few invented
/// repositories written from the frontend's types (`RepositoryBase`, `RepositoryInfo`), the
/// requests it was sent, and what they change.
@MainActor
public final class DashboardMarketplacePreviewServer {
    /// Every request the pages sent, in order.
    public private(set) var requests: [MarketplaceServerRequest] = []
    /// The config entries that were deleted, in order.
    public private(set) var deletedEntryIds: [String] = []
    /// How often the dashboards' resources were loaded again.
    public private(set) var reloads = 0

    /// `marketplace/info`
    public var info: HADashboardValue = .object([
        "categories": ["integration", "plugin", "template", "theme"], "country": "ALL", "debug": false,
        "disabled_reason": .null, "github_connected": true, "has_pending_tasks": false, "lovelace_mode": "storage",
        "stage": "running", "startup": false, "version": "3.0.0", "warning_accepted": true,
    ])
    /// The repositories in full, by id; the list leaves out what only a repository's page shows.
    public var repositories: [HADashboardValue] = DashboardMarketplacePreviewServer.repositories
    /// `marketplace/repository/releases`, the same for every repository.
    public var releases: HADashboardValue = DashboardMarketplacePreviewServer.releases
    /// The types an address can be added as.
    public var detected: HADashboardValue = ["categories": ["integration"]]
    /// The server's config entries.
    public var entries: [ConfigEntry] = DashboardMarketplacePreviewServer.entries
    /// What is said of the Marketplace's own config entry; empty for a server that says nothing.
    public var entryMessages: [HADashboardValue] = [DashboardMarketplacePreviewServer.entryMessage(state: "loaded")]
    /// How often the server says that a repository changed, all at once.
    public var repositoryMessages = 0
    /// How an installation goes, before it is done.
    public var progress: [HADashboardValue] = []
    public var reloadsResources = true
    /// The requests the server refuses, with what it says.
    public var failures: [(request: MarketplaceServerRequest, error: MarketplaceServerError)] = []
    /// Why the config entries cannot be read.
    public var entriesFailure: String?

    /// What of a repository only `marketplace/repository/info` tells.
    private static let detailFields: Set<String> = [
        "additional_info", "beta", "default_branch", "issues", "replaces_built_in", "update_entity_id",
        "version_or_commit",
    ]

    public init() {}

    // MARK: - Commands

    public func answer(_ request: MarketplaceServerRequest) -> Result<HADashboardValue, MarketplaceServerError> {
        requests.append(request)
        if let failure = failures.first(where: { $0.request == request }) {
            return .failure(failure.error)
        }
        switch request {
        case .info:
            return .success(info)
        case .acceptWarning:
            info = info.merging(["warning_accepted": true])
        case .connectGitHub:
            return .success(["flow_id": "github"])
        case .repositories:
            return .success(.array(repositories.map { repository in
                .object((repository.objectValue ?? [:]).filter { !Self.detailFields.contains($0.key) })
            }))
        case .detect:
            return .success(detected)
        case let .add(address, type):
            repositories.append(Self.added(address, type: type))
        case let .remove(id):
            repositories.removeAll { $0["id"]?.stringValue == id }
        case .dismissNew:
            for id in repositories.compactMap({ $0["id"]?.stringValue }) {
                dismissNew(id)
            }
        case let .dismissNewRepository(id):
            dismissNew(id)
        case let .repository(id):
            return repository(id).map { .success($0) }
                ?? .failure(MarketplaceServerError(message: "Repository with ID (\(id)) not found"))
        case .releases:
            return .success(releases)
        case let .install(id, version, _):
            install(id, version: version)
        case let .uninstall(id):
            change(id, [
                "installed": false, "installed_version": "", "pending_upgrade": false, "status": "default",
            ])
        case let .setPreReleases(id, isIncluded):
            change(id, ["beta": .bool(isIncluded)])
        case .refresh:
            break
        }
        return .success(.null)
    }

    private func repository(_ id: String) -> HADashboardValue? {
        repositories.first { $0["id"]?.stringValue == id }
    }

    private func change(_ id: String, _ fields: [String: HADashboardValue]) {
        repositories = repositories.map { $0["id"]?.stringValue == id ? $0.merging(fields) : $0 }
    }

    private func dismissNew(_ id: String) {
        guard repository(id)?["new"]?.boolValue == true else {
            return
        }
        change(id, ["new": false, "status": "default"])
    }

    private func install(_ id: String, version: String?) {
        let isIntegration = repository(id)?["category"]?.stringValue == MarketplaceRepositoryType.integration.rawValue
        let wasInstalled = repository(id)?["installed"]?.boolValue == true
        change(id, [
            "installed": true, "new": false, "pending_upgrade": false,
            "installed_version": version.map(HADashboardValue.string) ?? "",
            // A first installation can be set up right away, new code of a loaded one needs a restart.
            "status": isIntegration && wasInstalled ? "pending-restart" : "installed",
        ])
    }

    // MARK: - Subscriptions

    public func events(_ subscription: MarketplaceServerSubscription) -> AsyncStream<HADashboardValue> {
        let messages = switch subscription {
        case .configEntries: entryMessages
        case .installProgress: progress
        case .repository: [HADashboardValue](repeating: .null, count: repositoryMessages)
        case .config, .status, .stage: [HADashboardValue]()
        }
        return AsyncStream { continuation in
            for message in messages {
                continuation.yield(message)
            }
            // Then it ends, as a server does that closes the subscription: a test of what the
            // messages change comes to its end.
            continuation.finish()
        }
    }

    /// A message of `config_entries/subscribe` that says how the Marketplace's entry is.
    public static func entryMessage(
        state: String,
        reason: String? = nil,
        disabledBy: String? = nil
    ) -> HADashboardValue {
        .array([.object([
            "type": .null,
            "entry": .object([
                "entry_id": "marketplace", "domain": "marketplace", "title": "Marketplace", "source": "user",
                "state": .string(state), "reason": reason.map(HADashboardValue.string) ?? .null,
                "disabled_by": disabledBy.map(HADashboardValue.string) ?? .null, "supports_options": true,
            ]),
        ])])
    }

    // MARK: - What the pages ask of the rest of the server

    func configEntries() -> Result<[ConfigEntry], DashboardPanelError> {
        entriesFailure.map { .failure(DashboardPanelError(message: $0)) } ?? .success(entries)
    }

    func deleteConfigEntry(_ entryId: String) -> DashboardPanelError? {
        guard entries.contains(where: { $0.entryId == entryId }) else {
            return DashboardPanelError(message: "Config entry not found")
        }
        entries.removeAll { $0.entryId == entryId }
        deletedEntryIds.append(entryId)
        return nil
    }

    func reloadResources() {
        reloads += 1
    }

    public static let entries = [
        ConfigEntry(entryId: "marketplace", domain: "marketplace", title: "Marketplace", supportsOptions: true),
        ConfigEntry(entryId: "solar-roof", domain: "solar_forecast_plus", title: "Roof"),
        ConfigEntry(entryId: "solar-shed", domain: "solar_forecast_plus", title: "Garden shed", source: "ignore"),
    ]
}
