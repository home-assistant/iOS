import Foundation
import HADashboardUIKit

/// The words for the fixed vocabularies of the Marketplace. What this version does not know is
/// said as plainly as can be, never with the server's own word.
extension DashboardMarketplaceStrings {
    /// What the frontend shows where there is nothing to say.
    static let nothing = "-"

    /// A name, which no language translates.
    static let marketplaceName = "Marketplace"

    /// `common.type.<category>`
    func name(of type: MarketplaceRepositoryType) -> String {
        switch type {
        case .integration: commonTypeIntegration
        case .plugin: commonTypePlugin
        case .theme: commonTypeTheme
        case .template: commonTypeTemplate
        case .unknown: commonRepository
        }
    }

    /// `repository_status.<status>`
    func name(of status: MarketplaceRepositoryStatus) -> String {
        switch status {
        case .pendingRestart: repositoryStatusPendingRestart
        case .pendingUpgrade: repositoryStatusPendingUpgrade
        case .installed: repositoryStatusInstalled
        case .new: repositoryStatusNew
        case .available: repositoryStatusDefault
        case .unknown: Self.nothing
        }
    }

    /// `repository_source.<source>`
    func name(of source: MarketplaceSource) -> String {
        switch source {
        case .catalog: repositorySourceCatalog
        case .custom: repositorySourceCustom
        }
    }

    /// `tabs.<tab>`
    func name(of tab: MarketplaceTab) -> String {
        switch tab {
        case .discover: tabsDiscover
        case .browse: tabsBrowse
        case .installed: tabsInstalled
        }
    }

    /// `column.<column>`
    func name(of column: MarketplaceSortColumn) -> String {
        switch column {
        case .name: columnName
        case .downloads: columnDownloads
        case .stars: columnStars
        case .lastUpdated: columnLastUpdated
        case .installedVersion: columnInstalledVersion
        case .availableVersion: columnAvailableVersion
        case .status: columnStatus
        case .type: columnType
        case .source: columnSource
        }
    }

    /// `column.<column>`
    func name(of grouping: MarketplaceGrouping) -> String {
        switch grouping {
        case .status: columnStatus
        case .type: columnType
        case .source: columnSource
        }
    }

    /// The heading over a part of the list; `nil` for a list that is not grouped.
    func title(of kind: MarketplaceListSection.Kind) -> String? {
        switch kind {
        case let .status(status): name(of: status)
        case let .type(type): name(of: type)
        case let .source(source): name(of: source)
        case .all: nil
        }
    }

    /// `discover.<section>`
    func title(of section: MarketplaceDiscoverSection) -> String {
        switch section {
        case .popular: discoverPopular
        case .updated: discoverUpdated
        }
    }

    /// `dialog.disabled.reason.<reason>`
    func text(of reason: MarketplaceDisabledReason) -> String {
        switch reason {
        case .invalidToken: dialogDisabledReasonInvalidToken
        case .rateLimit: dialogDisabledReasonRateLimit
        case .removed: dialogDisabledReasonRemoved
        case .unknown: dialogDisabledReasonUnknown
        }
    }

    /// Why the newest version cannot be installed.
    func text(of block: MarketplaceInstallBlock) -> String {
        switch block {
        case let .requires(version): repositoryRequiresHomeassistant(version)
        case .requiresNewer: repositoryRequiresNewerHomeassistant
        }
    }

    /// What the server says went wrong (`marketplaceErrorMessage`).
    func text(of error: MarketplaceServerError) -> String {
        error.text(translate: translatedError) ?? commonUnknownError
    }

    /// What the list is ordered and grouped by where the order is that of the words.
    var listWords: MarketplaceListWords {
        MarketplaceListWords(
            type: { self.name(of: $0) },
            integrationCategory: integrationCategoryName,
            connectivity: connectivityName
        )
    }
}
