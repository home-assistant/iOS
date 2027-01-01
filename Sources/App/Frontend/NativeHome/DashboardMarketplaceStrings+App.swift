import HADashboardPanelsKit
import Shared

extension DashboardMarketplaceStrings {
    /// A name, which no language translates.
    private static let marketplaceName = "Marketplace"

    /// The Marketplace pages' words in the user's language, which are the frontend's. What the server names
    /// is not among them (``NativeHomeWords/nameMarketplaceFilters(in:)``).
    // swiftlint:disable:next function_body_length
    static func translated() -> DashboardMarketplaceStrings {
        let strings = DashboardMarketplaceStrings()
        strings.add = FrontendStrings.uiCommonAdd
        strings.cancel = FrontendStrings.uiCommonCancel
        strings.close = FrontendStrings.uiCommonClose
        strings.menu = FrontendStrings.uiCommonMenu
        strings.ok = FrontendStrings.uiCommonOk
        strings.remove = FrontendStrings.uiCommonRemove
        strings.update = FrontendStrings.uiCommonUpdate
        strings.filters = FrontendStrings.uiComponentsSubpageDataTableFilters
        strings.clearFilter = FrontendStrings.uiComponentsSubpageDataTableClearFilter
        strings.enterSelectionMode = FrontendStrings.uiComponentsSubpageDataTableEnterSelectionMode
        strings.exitSelectionMode = FrontendStrings.uiComponentsSubpageDataTableExitSelectionMode
        strings.selectAll = FrontendStrings.uiComponentsSubpageDataTableSelectAll
        strings.selectNone = FrontendStrings.uiComponentsSubpageDataTableSelectNone
        strings.notLoaded = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceNotLoaded,
            ["marketplace": marketplaceName]
        )
        strings.loadFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceLoadFailed,
            ["marketplace": marketplaceName, "error": $0]
        ) }
        strings.warningTitle = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceWarningTitle,
            ["marketplace": marketplaceName]
        )
        strings.warningIntro = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceWarningIntro,
            ["marketplace": marketplaceName]
        )
        strings.warningRisksTitle = FrontendStrings.uiPanelMarketplaceWarningRisksTitle
        strings.warningMindfulTitle = FrontendStrings.uiPanelMarketplaceWarningMindfulTitle
        strings.warningUnderstand = FrontendStrings.uiPanelMarketplaceWarningUnderstand
        strings.warningGoBack = FrontendStrings.uiPanelMarketplaceWarningGoBack
        strings.warningContinue = FrontendStrings.uiPanelMarketplaceWarningContinue
        strings.warningRisksAccess = FrontendStrings.uiPanelMarketplaceWarningRisksAccess
        strings.warningRisksInternet = FrontendStrings.uiPanelMarketplaceWarningRisksInternet
        strings.warningRisksData = FrontendStrings.uiPanelMarketplaceWarningRisksData
        strings.warningRisksStability = FrontendStrings.uiPanelMarketplaceWarningRisksStability
        strings.warningMindfulRead = FrontendStrings.uiPanelMarketplaceWarningMindfulRead
        strings.warningMindfulMonitor = FrontendStrings.uiPanelMarketplaceWarningMindfulMonitor
        strings.warningMindfulUninstall = FrontendStrings.uiPanelMarketplaceWarningMindfulUninstall
        strings.commonInstall = FrontendStrings.uiPanelMarketplaceCommonInstall
        strings.commonLearnMore = FrontendStrings.uiPanelMarketplaceCommonLearnMore
        strings.commonReload = FrontendStrings.uiPanelMarketplaceCommonReload
        strings.commonRepository = FrontendStrings.uiPanelMarketplaceCommonRepository
        strings.commonRetry = FrontendStrings.uiPanelMarketplaceCommonRetry
        strings.commonShow = FrontendStrings.uiPanelMarketplaceCommonShow
        strings.commonUnknownError = FrontendStrings.uiPanelMarketplaceCommonUnknownError
        strings.commonUninstall = FrontendStrings.uiPanelMarketplaceCommonUninstall
        strings.commonTypeIntegration = FrontendStrings.uiPanelMarketplaceCommonTypeIntegration
        strings.commonTypePlugin = FrontendStrings.uiPanelMarketplaceCommonTypePlugin
        strings.commonTypeTheme = FrontendStrings.uiPanelMarketplaceCommonTypeTheme
        strings.commonTypeTemplate = FrontendStrings.uiPanelMarketplaceCommonTypeTemplate
        strings.dashboardSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDashboardSearch,
            ["number": $0]
        ) }
        strings.dashboardEmptyHeader = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDashboardEmptyHeader,
            ["marketplace": marketplaceName]
        )
        strings.dashboardEmptyText = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDashboardEmptyText,
            ["marketplace": marketplaceName]
        )
        strings.dashboardNoData = FrontendStrings.uiPanelMarketplaceDashboardNoData
        strings.dashboardRepositoryNotFound = FrontendStrings.uiPanelMarketplaceDashboardRepositoryNotFound
        strings.entryDisabled = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceEntryDisabled,
            ["marketplace": marketplaceName]
        )
        strings.entryOpenIntegration = FrontendStrings.uiPanelMarketplaceEntryOpenIntegration
        strings.entryFailed = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceEntryFailed,
            ["marketplace": marketplaceName]
        )
        strings.entryFailedReason = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceEntryFailedReason,
            ["marketplace": marketplaceName, "reason": $0]
        ) }
        strings.entryRetrying = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceEntryRetrying,
            ["marketplace": marketplaceName]
        )
        strings.githubConnect = FrontendStrings.uiPanelMarketplaceGithubConnect
        strings.githubAddRepositoryNeedsGitHub = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceGithubAddRepositoryNeedsGithub,
            ["repository": $0]
        ) }
        strings.githubRateLimitedTitle = FrontendStrings.uiPanelMarketplaceGithubRateLimitedTitle
        strings.githubRateLimited = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceGithubRateLimited,
            ["marketplace": marketplaceName]
        )
        strings.columnName = FrontendStrings.uiPanelMarketplaceColumnName
        strings.columnDownloads = FrontendStrings.uiPanelMarketplaceColumnDownloads
        strings.columnStars = FrontendStrings.uiPanelMarketplaceColumnStars
        strings.columnInstalledVersion = FrontendStrings.uiPanelMarketplaceColumnInstalledVersion
        strings.columnAvailableVersion = FrontendStrings.uiPanelMarketplaceColumnAvailableVersion
        strings.columnStatus = FrontendStrings.uiPanelMarketplaceColumnStatus
        strings.columnType = FrontendStrings.uiPanelMarketplaceColumnType
        strings.columnSource = FrontendStrings.uiPanelMarketplaceColumnSource
        strings.columnLastUpdated = FrontendStrings.uiPanelMarketplaceColumnLastUpdated
        strings.myNotSupported = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceMyNotSupported,
            ["link": $0]
        ) }
        strings.myFaqLink = FrontendStrings.uiPanelMarketplaceMyFaqLink
        strings.myError = FrontendStrings.uiPanelMarketplaceMyError
        strings.myRepositoryNotFound = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceMyRepositoryNotFound,
            ["repository": $0]
        ) }
        strings.myAddRepositoryTitle = FrontendStrings.uiPanelMarketplaceMyAddRepositoryTitle
        strings.myAddRepositoryDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceMyAddRepositoryDescription,
            ["repository": $0, "marketplace": marketplaceName]
        ) }
        strings.filtersStatus = FrontendStrings.uiPanelMarketplaceFiltersStatus
        strings.filtersType = FrontendStrings.uiPanelMarketplaceFiltersType
        strings.filtersSource = FrontendStrings.uiPanelMarketplaceFiltersSource
        strings.filtersIntegrationCategory = FrontendStrings.uiPanelMarketplaceFiltersIntegrationCategory
        strings.filtersConnectivity = FrontendStrings.uiPanelMarketplaceFiltersConnectivity
        strings.dialogCustomRepositoriesTitle = FrontendStrings.uiPanelMarketplaceDialogCustomRepositoriesTitle
        strings.dialogCustomRepositoriesIntro = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogCustomRepositoriesIntro,
            ["marketplace": marketplaceName]
        )
        strings.dialogCustomRepositoriesLink = FrontendStrings.uiPanelMarketplaceDialogCustomRepositoriesLink
        strings.dialogCustomRepositoriesLinkHelper = FrontendStrings
            .uiPanelMarketplaceDialogCustomRepositoriesLinkHelper
        strings.dialogCustomRepositoriesType = FrontendStrings.uiPanelMarketplaceDialogCustomRepositoriesType
        strings.dialogCustomRepositoriesTypeHelper = FrontendStrings
            .uiPanelMarketplaceDialogCustomRepositoriesTypeHelper
        strings.dialogCustomRepositoriesTypeUnknown = FrontendStrings
            .uiPanelMarketplaceDialogCustomRepositoriesTypeUnknown
        strings.dialogCustomRepositoriesTypeSeveral = FrontendStrings
            .uiPanelMarketplaceDialogCustomRepositoriesTypeSeveral
        strings.dialogCustomRepositoriesGitHubNeeded = FrontendStrings
            .uiPanelMarketplaceDialogCustomRepositoriesGithubNeeded
        strings.customRepositoriesTitle = FrontendStrings.uiPanelMarketplaceCustomRepositoriesTitle
        strings.customRepositoriesNoRepositories = FrontendStrings.uiPanelMarketplaceCustomRepositoriesNoRepositories
        strings.customRepositoriesRemoveTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceCustomRepositoriesRemoveTitle,
            ["name": $0]
        ) }
        strings.customRepositoriesRemoveText = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceCustomRepositoriesRemoveText,
            ["marketplace": marketplaceName]
        )
        strings.customRepositoriesRemoveInstalled = FrontendStrings.uiPanelMarketplaceCustomRepositoriesRemoveInstalled
        strings.customRepositoriesRemoveSelectedTitle = FrontendStrings
            .uiPanelMarketplaceCustomRepositoriesRemoveSelectedTitle
        strings.customRepositoriesRemoveSelectedText = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceCustomRepositoriesRemoveSelectedText,
            ["count": $0, "marketplace": marketplaceName]
        ) }
        strings.customRepositoriesRemoveFailedTitle = FrontendStrings
            .uiPanelMarketplaceCustomRepositoriesRemoveFailedTitle
        strings.customRepositoriesRemoveFailed = FrontendStrings.uiPanelMarketplaceCustomRepositoriesRemoveFailed
        strings.dialogInstallLoading = FrontendStrings.uiPanelMarketplaceDialogInstallLoading
        strings.dialogInstallAlreadyInstalling = FrontendStrings.uiPanelMarketplaceDialogInstallAlreadyInstalling
        strings.dialogInstallInstallFailed = FrontendStrings.uiPanelMarketplaceDialogInstallInstallFailed
        strings.dialogInstallPreRelease = FrontendStrings.uiPanelMarketplaceDialogInstallPreRelease
        strings.dialogInstallReleaseInstalled = FrontendStrings.uiPanelMarketplaceDialogInstallReleaseInstalled
        strings.dialogInstallReleaseLatest = FrontendStrings.uiPanelMarketplaceDialogInstallReleaseLatest
        strings.dialogInstallInstallIntro = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallInstallIntro,
            ["name": $0, "version": $1]
        ) }
        strings.dialogInstallUpdateIntro = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallUpdateIntro,
            ["name": $0, "installed": $1, "version": $2]
        ) }
        strings.dialogInstallReinstallIntro = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallReinstallIntro,
            ["version": $0, "name": $1]
        ) }
        strings.dialogInstallNoReleases = FrontendStrings.uiPanelMarketplaceDialogInstallNoReleases
        strings.dialogInstallRelease = FrontendStrings.uiPanelMarketplaceDialogInstallRelease
        strings.dialogInstallReleaseWarning = FrontendStrings.uiPanelMarketplaceDialogInstallReleaseWarning
        strings.dialogInstallOlderVersionHint = FrontendStrings.uiPanelMarketplaceDialogInstallOlderVersionHint
        strings.dialogInstallRestart = FrontendStrings.uiPanelMarketplaceDialogInstallRestart
        strings.dialogInstallLovelaceInstruction = FrontendStrings.uiPanelMarketplaceDialogInstallLovelaceInstruction
        strings.dialogInstallReleasesFailed = FrontendStrings.uiPanelMarketplaceDialogInstallReleasesFailed
        strings.dialogInstallNewInstallTitle = FrontendStrings.uiPanelMarketplaceDialogInstallNewInstallTitle
        strings.dialogInstallNewInstallWarning = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallNewInstallWarning,
            ["repository": $0, "authors": $1]
        ) }
        strings.dialogInstallReplacesBuiltInTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallReplacesBuiltInTitle,
            ["domain": $0]
        ) }
        strings.dialogInstallReplacesBuiltInWarning = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallReplacesBuiltInWarning,
            ["repository": $0, "domain": $1]
        ) }
        strings.dialogInstallReplacesBuiltInConfirm = FrontendStrings
            .uiPanelMarketplaceDialogInstallReplacesBuiltInConfirm
        strings.dialogInstallInstalledTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallInstalledTitle,
            ["name": $0]
        ) }
        strings.dialogInstallInstalledWithoutSetUp = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInstallInstalledWithoutSetUp,
            ["name": $0]
        ) }
        strings.dialogInstallViewDocumentation = FrontendStrings.uiPanelMarketplaceDialogInstallViewDocumentation
        strings.discoverTitle = FrontendStrings.uiPanelMarketplaceDiscoverTitle
        strings.discoverIntro = FrontendStrings.uiPanelMarketplaceDiscoverIntro
        strings.discoverPopular = FrontendStrings.uiPanelMarketplaceDiscoverPopular
        strings.discoverUpdated = FrontendStrings.uiPanelMarketplaceDiscoverUpdated
        strings.discoverSeeAll = FrontendStrings.uiPanelMarketplaceDiscoverSeeAll
        strings.tabsDiscover = FrontendStrings.uiPanelMarketplaceTabsDiscover
        strings.tabsBrowse = FrontendStrings.uiPanelMarketplaceTabsBrowse
        strings.tabsInstalled = FrontendStrings.uiPanelMarketplaceTabsInstalled
        strings.tabsUpdates = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceTabsUpdates,
            ["count": $0]
        ) }
        strings.tabsAddFromLink = FrontendStrings.uiPanelMarketplaceTabsAddFromLink
        strings.repositoryVersionInstalled = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryVersionInstalled,
            ["version": $0]
        ) }
        strings.repositoryVersionUpdate = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryVersionUpdate,
            ["installed": $0, "version": $1]
        ) }
        strings.repositoryVersionSkipped = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryVersionSkipped,
            ["installed": $0, "version": $1]
        ) }
        strings.repositoryRequiresHomeassistant = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryRequiresHomeassistant,
            ["version": $0]
        ) }
        strings.repositoryRequiresNewerHomeassistant = FrontendStrings
            .uiPanelMarketplaceRepositoryRequiresNewerHomeassistant
        strings.repositoryEarlierVersionHint = FrontendStrings.uiPanelMarketplaceRepositoryEarlierVersionHint
        strings.standingNotInstalled = FrontendStrings.uiPanelMarketplaceRepositoryStatusNotInstalled
        strings.standingAvailable = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryStatusAvailable,
            ["version": $0]
        ) }
        strings.standingUpdateAvailable = FrontendStrings.uiPanelMarketplaceRepositoryStatusUpdateAvailable
        strings.standingPendingRestart = FrontendStrings.uiPanelMarketplaceRepositoryStatusPendingRestart
        strings.repositoryCommunityTitle = FrontendStrings.uiPanelMarketplaceRepositoryCommunityTitle
        strings.repositoryCommunityMadeBy = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryCommunityMadeBy,
            ["authors": $0, "count": $1]
        ) }
        strings.repositoryCommunityMadeByCommunity = FrontendStrings
            .uiPanelMarketplaceRepositoryCommunityMadeByCommunity
        strings.repositoryCommunityLastChange = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryCommunityLastChange,
            ["time": $0]
        ) }
        strings.repositoryCommunityDownloads = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryCommunityDownloads,
            ["number": $0, "count": $1]
        ) }
        strings.repositoryCommunityStars = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryCommunityStars,
            ["number": $0, "count": $1]
        ) }
        strings.repositoryCommunityOpenIssuesAndPrs = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryCommunityOpenIssuesAndPrs,
            ["number": $0, "count": $1]
        ) }
        strings.repositoryCommunityNoOpenIssuesAndPrs = FrontendStrings
            .uiPanelMarketplaceRepositoryCommunityNoOpenIssuesAndPrs
        strings.repositoryDetailsRequires = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryDetailsRequires,
            ["version": $0]
        ) }
        strings.repositoryDetailsPreReleasesIncluded = FrontendStrings
            .uiPanelMarketplaceRepositoryDetailsPreReleasesIncluded
        strings.repositoryDetailsSourceCode = FrontendStrings.uiPanelMarketplaceRepositoryDetailsSourceCode
        strings.repositoryDetailsIssueTracker = FrontendStrings.uiPanelMarketplaceRepositoryDetailsIssueTracker
        strings.repositoryNextStepRestart = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepRestart,
            ["name": $0]
        ) }
        strings.repositoryNextStepRestartButton = FrontendStrings.uiPanelMarketplaceRepositoryNextStepRestartButton
        strings.repositoryNextStepIntegrationSetUp = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepIntegrationSetUp,
            ["name": $0]
        ) }
        strings.repositoryNextStepOpenIntegration = FrontendStrings.uiPanelMarketplaceRepositoryNextStepOpenIntegration
        strings.repositoryNextStepIntegrationToSetUp = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepIntegrationToSetUp,
            ["name": $0]
        ) }
        strings.repositoryNextStepSetUp = FrontendStrings.uiPanelMarketplaceRepositoryNextStepSetUp
        strings.repositoryNextStepIntegrationWithoutSetUp = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepIntegrationWithoutSetUp,
            ["name": $0]
        ) }
        strings.repositoryNextStepPlugin = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepPlugin,
            ["name": $0]
        ) }
        strings.repositoryNextStepTheme = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepTheme,
            ["name": $0]
        ) }
        strings.repositoryNextStepOpenProfile = FrontendStrings.uiPanelMarketplaceRepositoryNextStepOpenProfile
        strings.repositoryNextStepTemplate = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceRepositoryNextStepTemplate,
            ["name": $0]
        ) }
        strings.repositoryMenuDismissNew = FrontendStrings.uiPanelMarketplaceRepositoryMenuDismissNew
        strings.repositoryMenuExcludePreReleases = FrontendStrings.uiPanelMarketplaceRepositoryMenuExcludePreReleases
        strings.repositoryMenuIncludePreReleases = FrontendStrings.uiPanelMarketplaceRepositoryMenuIncludePreReleases
        strings.repositoryMenuIssueTracker = FrontendStrings.uiPanelMarketplaceRepositoryMenuIssueTracker
        strings.repositoryMenuInstallOtherVersion = FrontendStrings.uiPanelMarketplaceRepositoryMenuInstallOtherVersion
        strings.repositoryMenuReinstall = FrontendStrings.uiPanelMarketplaceRepositoryMenuReinstall
        strings.repositoryMenuUpdateInformation = FrontendStrings.uiPanelMarketplaceRepositoryMenuUpdateInformation
        strings.repositorySourceCatalog = FrontendStrings.uiPanelMarketplaceRepositorySourceCatalog
        strings.repositorySourceCustom = FrontendStrings.uiPanelMarketplaceRepositorySourceCustom
        strings.repositoryStatusPendingRestart = FrontendStrings.uiPanelMarketplaceRepositoryStatusPendingRestart
        strings.repositoryStatusPendingUpgrade = FrontendStrings.uiPanelMarketplaceRepositoryStatusPendingUpgrade
        strings.repositoryStatusInstalled = FrontendStrings.uiPanelMarketplaceRepositoryStatusInstalled
        strings.repositoryStatusNew = FrontendStrings.uiPanelMarketplaceRepositoryStatusNew
        strings.repositoryStatusDefault = FrontendStrings.uiPanelMarketplaceRepositoryStatusDefault
        strings.repositoryStatusUpdateSkipped = FrontendStrings.uiPanelMarketplaceRepositoryStatusUpdateSkipped
        strings.menuCustomRepositories = FrontendStrings.uiPanelMarketplaceMenuCustomRepositories
        strings.menuDismiss = FrontendStrings.uiPanelMarketplaceMenuDismiss
        strings.menuDocumentation = FrontendStrings.uiPanelMarketplaceMenuDocumentation
        strings.menuDownloadSource = FrontendStrings.uiPanelMarketplaceMenuDownloadSource
        strings.dialogErrorTitle = FrontendStrings.uiPanelMarketplaceDialogErrorTitle
        strings.dialogDismissNewTitle = FrontendStrings.uiPanelMarketplaceDialogDismissNewTitle
        strings.dialogDismissNewText = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogDismissNewText,
            ["count": $0]
        ) }
        strings.dialogDismissNewConfirm = FrontendStrings.uiPanelMarketplaceDialogDismissNewConfirm
        strings.dialogReloadDescription = FrontendStrings.uiPanelMarketplaceDialogReloadDescription
        strings.dialogReloadConfirm = FrontendStrings.uiPanelMarketplaceDialogReloadConfirm
        strings.dialogIncludePreReleasesTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogIncludePreReleasesTitle,
            ["name": $0]
        ) }
        strings.dialogIncludePreReleasesText = FrontendStrings.uiPanelMarketplaceDialogIncludePreReleasesText
        strings.dialogIncludePreReleasesConfirm = FrontendStrings.uiPanelMarketplaceDialogIncludePreReleasesConfirm
        strings.dialogUninstallTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogUninstallTitle,
            ["name": $0]
        ) }
        strings.dialogUninstallMessage = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogUninstallMessage,
            ["marketplace": marketplaceName]
        )
        strings.dialogUninstallSelectedTitle = FrontendStrings.uiPanelMarketplaceDialogUninstallSelectedTitle
        strings.dialogUninstallSelected = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogUninstallSelected,
            ["count": $0, "marketplace": marketplaceName]
        ) }
        strings.dialogUninstallSelectedInUse = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogUninstallSelectedInUse,
            ["count": $0, "in_use": $1]
        ) }
        strings.dialogUninstallCheckFailedTitle = FrontendStrings.uiPanelMarketplaceDialogUninstallCheckFailedTitle
        strings.dialogUninstallCheckFailed = FrontendStrings.uiPanelMarketplaceDialogUninstallCheckFailed
        strings.dialogUninstallFailedTitle = FrontendStrings.uiPanelMarketplaceDialogUninstallFailedTitle
        strings.dialogUninstallFailed = FrontendStrings.uiPanelMarketplaceDialogUninstallFailed
        strings.dialogDisabledTitle = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogDisabledTitle,
            ["marketplace": marketplaceName]
        )
        strings.dialogDisabledReasonInvalidToken = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogDisabledReasonInvalidToken,
            ["marketplace": marketplaceName]
        )
        strings.dialogDisabledReasonRateLimit = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogDisabledReasonRateLimit,
            ["marketplace": marketplaceName]
        )
        strings.dialogDisabledReasonRemoved = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogDisabledReasonRemoved,
            ["marketplace": marketplaceName]
        )
        strings.dialogDisabledReasonUnknown = FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogDisabledReasonUnknown,
            ["marketplace": marketplaceName]
        )
        strings.dialogInUseTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInUseTitle,
            ["name": $0]
        ) }
        strings.dialogInUseMessage = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInUseMessage,
            ["name": $0, "marketplace": marketplaceName]
        ) }
        strings.dialogInUseIgnored = FrontendStrings.uiPanelMarketplaceDialogInUseIgnored
        strings.dialogInUseViewIntegration = FrontendStrings.uiPanelMarketplaceDialogInUseViewIntegration
        strings.dialogInUseDeleteAndUninstall = FrontendStrings.uiPanelMarketplaceDialogInUseDeleteAndUninstall
        strings.dialogInUseConfirmTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInUseConfirmTitle,
            ["name": $0]
        ) }
        strings.dialogInUseConfirmMessage = { FrontendStrings.format(
            FrontendStrings.uiPanelMarketplaceDialogInUseConfirmMessage,
            ["count": $0, "name": $1]
        ) }
        strings.offerUninstallTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryMarketplaceUninstallTitle,
            ["name": $0]
        ) }
        strings.offerUninstallText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryMarketplaceUninstallText,
            ["name": $0, "marketplace": marketplaceName]
        ) }
        strings.offerUninstallConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryMarketplaceUninstallConfirm
        strings.offerUninstallDismiss = FrontendStrings.uiPanelConfigIntegrationsConfigEntryMarketplaceUninstallDismiss
        strings.offerUninstallFailed = FrontendStrings.uiPanelConfigIntegrationsConfigEntryMarketplaceUninstallFailed
        return strings
    }
}
