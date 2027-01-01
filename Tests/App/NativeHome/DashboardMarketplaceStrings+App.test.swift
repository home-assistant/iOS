import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Marketplace pages' words in the app's language: in English each is the package's own, whatever it
/// names or counts, which is the frontend's. A word wired to another's translation does not pass.
@MainActor
struct DashboardMarketplaceStringsAppTests {
    private let app = DashboardMarketplaceStrings.translated()
    private let package = DashboardMarketplaceStrings()

    @Test func thePlainWordsAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, String>)] = [
            ("add", \.add),
            ("cancel", \.cancel),
            ("close", \.close),
            ("menu", \.menu),
            ("ok", \.ok),
            ("remove", \.remove),
            ("update", \.update),
            ("filters", \.filters),
            ("clearFilter", \.clearFilter),
            ("enterSelectionMode", \.enterSelectionMode),
            ("exitSelectionMode", \.exitSelectionMode),
            ("selectAll", \.selectAll),
            ("selectNone", \.selectNone),
            ("notLoaded", \.notLoaded),
            ("warningTitle", \.warningTitle),
            ("warningIntro", \.warningIntro),
            ("warningRisksTitle", \.warningRisksTitle),
            ("warningMindfulTitle", \.warningMindfulTitle),
            ("warningUnderstand", \.warningUnderstand),
            ("warningGoBack", \.warningGoBack),
            ("warningContinue", \.warningContinue),
            ("warningRisksAccess", \.warningRisksAccess),
            ("warningRisksInternet", \.warningRisksInternet),
            ("warningRisksData", \.warningRisksData),
            ("warningRisksStability", \.warningRisksStability),
            ("warningMindfulRead", \.warningMindfulRead),
            ("warningMindfulMonitor", \.warningMindfulMonitor),
            ("warningMindfulUninstall", \.warningMindfulUninstall),
            ("commonInstall", \.commonInstall),
            ("commonLearnMore", \.commonLearnMore),
            ("commonReload", \.commonReload),
            ("commonRepository", \.commonRepository),
            ("commonRetry", \.commonRetry),
            ("commonShow", \.commonShow),
            ("commonUnknownError", \.commonUnknownError),
            ("commonUninstall", \.commonUninstall),
            ("commonTypeIntegration", \.commonTypeIntegration),
            ("commonTypePlugin", \.commonTypePlugin),
            ("commonTypeTheme", \.commonTypeTheme),
            ("commonTypeTemplate", \.commonTypeTemplate),
            ("dashboardEmptyHeader", \.dashboardEmptyHeader),
            ("dashboardEmptyText", \.dashboardEmptyText),
            ("dashboardNoData", \.dashboardNoData),
            ("dashboardRepositoryNotFound", \.dashboardRepositoryNotFound),
            ("entryDisabled", \.entryDisabled),
            ("entryOpenIntegration", \.entryOpenIntegration),
            ("entryFailed", \.entryFailed),
            ("entryRetrying", \.entryRetrying),
            ("githubConnect", \.githubConnect),
            ("githubRateLimitedTitle", \.githubRateLimitedTitle),
            ("githubRateLimited", \.githubRateLimited),
            ("columnName", \.columnName),
            ("columnDownloads", \.columnDownloads),
            ("columnStars", \.columnStars),
            ("columnInstalledVersion", \.columnInstalledVersion),
            ("columnAvailableVersion", \.columnAvailableVersion),
            ("columnStatus", \.columnStatus),
            ("columnType", \.columnType),
            ("columnSource", \.columnSource),
            ("columnLastUpdated", \.columnLastUpdated),
            ("myFaqLink", \.myFaqLink),
            ("myError", \.myError),
            ("myAddRepositoryTitle", \.myAddRepositoryTitle),
            ("filtersStatus", \.filtersStatus),
            ("filtersType", \.filtersType),
            ("filtersSource", \.filtersSource),
            ("filtersIntegrationCategory", \.filtersIntegrationCategory),
            ("filtersConnectivity", \.filtersConnectivity),
            ("dialogCustomRepositoriesTitle", \.dialogCustomRepositoriesTitle),
            ("dialogCustomRepositoriesIntro", \.dialogCustomRepositoriesIntro),
            ("dialogCustomRepositoriesLink", \.dialogCustomRepositoriesLink),
            ("dialogCustomRepositoriesLinkHelper", \.dialogCustomRepositoriesLinkHelper),
            ("dialogCustomRepositoriesType", \.dialogCustomRepositoriesType),
            ("dialogCustomRepositoriesTypeHelper", \.dialogCustomRepositoriesTypeHelper),
            ("dialogCustomRepositoriesTypeUnknown", \.dialogCustomRepositoriesTypeUnknown),
            ("dialogCustomRepositoriesTypeSeveral", \.dialogCustomRepositoriesTypeSeveral),
            ("dialogCustomRepositoriesGitHubNeeded", \.dialogCustomRepositoriesGitHubNeeded),
            ("customRepositoriesTitle", \.customRepositoriesTitle),
            ("customRepositoriesNoRepositories", \.customRepositoriesNoRepositories),
            ("customRepositoriesRemoveText", \.customRepositoriesRemoveText),
            ("customRepositoriesRemoveInstalled", \.customRepositoriesRemoveInstalled),
            ("customRepositoriesRemoveSelectedTitle", \.customRepositoriesRemoveSelectedTitle),
            ("customRepositoriesRemoveFailedTitle", \.customRepositoriesRemoveFailedTitle),
            ("customRepositoriesRemoveFailed", \.customRepositoriesRemoveFailed),
            ("dialogInstallLoading", \.dialogInstallLoading),
            ("dialogInstallAlreadyInstalling", \.dialogInstallAlreadyInstalling),
            ("dialogInstallInstallFailed", \.dialogInstallInstallFailed),
            ("dialogInstallPreRelease", \.dialogInstallPreRelease),
            ("dialogInstallReleaseInstalled", \.dialogInstallReleaseInstalled),
            ("dialogInstallReleaseLatest", \.dialogInstallReleaseLatest),
            ("dialogInstallNoReleases", \.dialogInstallNoReleases),
            ("dialogInstallRelease", \.dialogInstallRelease),
            ("dialogInstallReleaseWarning", \.dialogInstallReleaseWarning),
            ("dialogInstallOlderVersionHint", \.dialogInstallOlderVersionHint),
            ("dialogInstallRestart", \.dialogInstallRestart),
            ("dialogInstallLovelaceInstruction", \.dialogInstallLovelaceInstruction),
            ("dialogInstallReleasesFailed", \.dialogInstallReleasesFailed),
            ("dialogInstallNewInstallTitle", \.dialogInstallNewInstallTitle),
            ("dialogInstallReplacesBuiltInConfirm", \.dialogInstallReplacesBuiltInConfirm),
            ("dialogInstallViewDocumentation", \.dialogInstallViewDocumentation),
            ("discoverTitle", \.discoverTitle),
            ("discoverIntro", \.discoverIntro),
            ("discoverPopular", \.discoverPopular),
            ("discoverUpdated", \.discoverUpdated),
            ("discoverSeeAll", \.discoverSeeAll),
            ("tabsDiscover", \.tabsDiscover),
            ("tabsBrowse", \.tabsBrowse),
            ("tabsInstalled", \.tabsInstalled),
            ("tabsAddFromLink", \.tabsAddFromLink),
            ("repositoryRequiresNewerHomeassistant", \.repositoryRequiresNewerHomeassistant),
            ("repositoryEarlierVersionHint", \.repositoryEarlierVersionHint),
            ("standingNotInstalled", \.standingNotInstalled),
            ("standingUpdateAvailable", \.standingUpdateAvailable),
            ("standingPendingRestart", \.standingPendingRestart),
            ("repositoryCommunityTitle", \.repositoryCommunityTitle),
            ("repositoryCommunityMadeByCommunity", \.repositoryCommunityMadeByCommunity),
            ("repositoryCommunityNoOpenIssuesAndPrs", \.repositoryCommunityNoOpenIssuesAndPrs),
            ("repositoryDetailsPreReleasesIncluded", \.repositoryDetailsPreReleasesIncluded),
            ("repositoryDetailsSourceCode", \.repositoryDetailsSourceCode),
            ("repositoryDetailsIssueTracker", \.repositoryDetailsIssueTracker),
            ("repositoryNextStepRestartButton", \.repositoryNextStepRestartButton),
            ("repositoryNextStepOpenIntegration", \.repositoryNextStepOpenIntegration),
            ("repositoryNextStepSetUp", \.repositoryNextStepSetUp),
            ("repositoryNextStepOpenProfile", \.repositoryNextStepOpenProfile),
            ("repositoryMenuDismissNew", \.repositoryMenuDismissNew),
            ("repositoryMenuExcludePreReleases", \.repositoryMenuExcludePreReleases),
            ("repositoryMenuIncludePreReleases", \.repositoryMenuIncludePreReleases),
            ("repositoryMenuIssueTracker", \.repositoryMenuIssueTracker),
            ("repositoryMenuInstallOtherVersion", \.repositoryMenuInstallOtherVersion),
            ("repositoryMenuReinstall", \.repositoryMenuReinstall),
            ("repositoryMenuUpdateInformation", \.repositoryMenuUpdateInformation),
            ("repositorySourceCatalog", \.repositorySourceCatalog),
            ("repositorySourceCustom", \.repositorySourceCustom),
            ("repositoryStatusPendingRestart", \.repositoryStatusPendingRestart),
            ("repositoryStatusPendingUpgrade", \.repositoryStatusPendingUpgrade),
            ("repositoryStatusInstalled", \.repositoryStatusInstalled),
            ("repositoryStatusNew", \.repositoryStatusNew),
            ("repositoryStatusDefault", \.repositoryStatusDefault),
            ("repositoryStatusUpdateSkipped", \.repositoryStatusUpdateSkipped),
            ("menuCustomRepositories", \.menuCustomRepositories),
            ("menuDismiss", \.menuDismiss),
            ("menuDocumentation", \.menuDocumentation),
            ("menuDownloadSource", \.menuDownloadSource),
            ("dialogErrorTitle", \.dialogErrorTitle),
            ("dialogDismissNewTitle", \.dialogDismissNewTitle),
            ("dialogDismissNewConfirm", \.dialogDismissNewConfirm),
            ("dialogReloadDescription", \.dialogReloadDescription),
            ("dialogReloadConfirm", \.dialogReloadConfirm),
            ("dialogIncludePreReleasesText", \.dialogIncludePreReleasesText),
            ("dialogIncludePreReleasesConfirm", \.dialogIncludePreReleasesConfirm),
            ("dialogUninstallMessage", \.dialogUninstallMessage),
            ("dialogUninstallSelectedTitle", \.dialogUninstallSelectedTitle),
            ("dialogUninstallCheckFailedTitle", \.dialogUninstallCheckFailedTitle),
            ("dialogUninstallCheckFailed", \.dialogUninstallCheckFailed),
            ("dialogUninstallFailedTitle", \.dialogUninstallFailedTitle),
            ("dialogUninstallFailed", \.dialogUninstallFailed),
            ("dialogDisabledTitle", \.dialogDisabledTitle),
            ("dialogDisabledReasonInvalidToken", \.dialogDisabledReasonInvalidToken),
            ("dialogDisabledReasonRateLimit", \.dialogDisabledReasonRateLimit),
            ("dialogDisabledReasonRemoved", \.dialogDisabledReasonRemoved),
            ("dialogDisabledReasonUnknown", \.dialogDisabledReasonUnknown),
            ("dialogInUseIgnored", \.dialogInUseIgnored),
            ("dialogInUseViewIntegration", \.dialogInUseViewIntegration),
            ("dialogInUseDeleteAndUninstall", \.dialogInUseDeleteAndUninstall),
            ("offerUninstallConfirm", \.offerUninstallConfirm),
            ("offerUninstallDismiss", \.offerUninstallDismiss),
            ("offerUninstallFailed", \.offerUninstallFailed),
        ]
        for word in words {
            #expect(app[keyPath: word.path] == package[keyPath: word.path], "\(word.name)")
        }
    }

    @Test func theWordsOfStringAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (String) -> String>)] = [
            ("loadFailed", \.loadFailed),
            ("entryFailedReason", \.entryFailedReason),
            ("githubAddRepositoryNeedsGitHub", \.githubAddRepositoryNeedsGitHub),
            ("myNotSupported", \.myNotSupported),
            ("myRepositoryNotFound", \.myRepositoryNotFound),
            ("myAddRepositoryDescription", \.myAddRepositoryDescription),
            ("customRepositoriesRemoveTitle", \.customRepositoriesRemoveTitle),
            ("dialogInstallReplacesBuiltInTitle", \.dialogInstallReplacesBuiltInTitle),
            ("dialogInstallInstalledTitle", \.dialogInstallInstalledTitle),
            ("dialogInstallInstalledWithoutSetUp", \.dialogInstallInstalledWithoutSetUp),
            ("repositoryVersionInstalled", \.repositoryVersionInstalled),
            ("repositoryRequiresHomeassistant", \.repositoryRequiresHomeassistant),
            ("standingAvailable", \.standingAvailable),
            ("repositoryCommunityLastChange", \.repositoryCommunityLastChange),
            ("repositoryDetailsRequires", \.repositoryDetailsRequires),
            ("repositoryNextStepRestart", \.repositoryNextStepRestart),
            ("repositoryNextStepIntegrationSetUp", \.repositoryNextStepIntegrationSetUp),
            ("repositoryNextStepIntegrationToSetUp", \.repositoryNextStepIntegrationToSetUp),
            ("repositoryNextStepIntegrationWithoutSetUp", \.repositoryNextStepIntegrationWithoutSetUp),
            ("repositoryNextStepPlugin", \.repositoryNextStepPlugin),
            ("repositoryNextStepTheme", \.repositoryNextStepTheme),
            ("repositoryNextStepTemplate", \.repositoryNextStepTemplate),
            ("dialogIncludePreReleasesTitle", \.dialogIncludePreReleasesTitle),
            ("dialogUninstallTitle", \.dialogUninstallTitle),
            ("dialogInUseTitle", \.dialogInUseTitle),
            ("dialogInUseMessage", \.dialogInUseMessage),
            ("dialogInUseConfirmTitle", \.dialogInUseConfirmTitle),
            ("offerUninstallTitle", \.offerUninstallTitle),
            ("offerUninstallText", \.offerUninstallText),
        ]
        for word in words {
            #expect(app[keyPath: word.path]("Tide Clock") == package[keyPath: word.path]("Tide Clock"), "\(word.name)")
        }
    }

    @Test func theWordsOfIntAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (Int) -> String>)] = [
            ("dashboardSearch", \.dashboardSearch),
            ("customRepositoriesRemoveSelectedText", \.customRepositoriesRemoveSelectedText),
            ("tabsUpdates", \.tabsUpdates),
            ("dialogDismissNewText", \.dialogDismissNewText),
            ("dialogUninstallSelected", \.dialogUninstallSelected),
        ]
        for word in words {
            for count in [1, 3] {
                #expect(
                    app[keyPath: word.path](count) == package[keyPath: word.path](count),
                    "\(word.name) of \(count)"
                )
            }
        }
    }

    @Test func theWordsOfStringStringAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (String, String) -> String>)] = [
            ("dialogInstallInstallIntro", \.dialogInstallInstallIntro),
            ("dialogInstallReinstallIntro", \.dialogInstallReinstallIntro),
            ("dialogInstallNewInstallWarning", \.dialogInstallNewInstallWarning),
            ("dialogInstallReplacesBuiltInWarning", \.dialogInstallReplacesBuiltInWarning),
            ("repositoryVersionUpdate", \.repositoryVersionUpdate),
            ("repositoryVersionSkipped", \.repositoryVersionSkipped),
        ]
        for word in words {
            #expect(
                app[keyPath: word.path]("Tide Clock", "2.0.0") == package[keyPath: word.path]("Tide Clock", "2.0.0"),
                "\(word.name)"
            )
        }
    }

    @Test func theWordsOfStringStringStringAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (String, String, String) -> String>)] = [
            ("dialogInstallUpdateIntro", \.dialogInstallUpdateIntro),
        ]
        for word in words {
            #expect(
                app[keyPath: word.path]("Tide Clock", "2.0.0", "2.1.0") ==
                    package[keyPath: word.path]("Tide Clock", "2.0.0", "2.1.0"),
                "\(word.name)"
            )
        }
    }

    @Test func theWordsOfStringIntAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (String, Int) -> String>)] = [
            ("repositoryCommunityMadeBy", \.repositoryCommunityMadeBy),
        ]
        for word in words {
            for count in [1, 3] {
                #expect(
                    app[keyPath: word.path]("Tide Clock", count) == package[keyPath: word.path]("Tide Clock", count),
                    "\(word.name) of \(count)"
                )
            }
        }
    }

    @Test func theWordsOfIntStringAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (Int, String) -> String>)] = [
            ("repositoryCommunityDownloads", \.repositoryCommunityDownloads),
            ("repositoryCommunityStars", \.repositoryCommunityStars),
            ("repositoryCommunityOpenIssuesAndPrs", \.repositoryCommunityOpenIssuesAndPrs),
            ("dialogInUseConfirmMessage", \.dialogInUseConfirmMessage),
        ]
        for word in words {
            for count in [1, 3] {
                #expect(
                    app[keyPath: word.path](count, "2.0.0") == package[keyPath: word.path](count, "2.0.0"),
                    "\(word.name) of \(count)"
                )
            }
        }
    }

    @Test func theWordsOfIntIntAreTheFrontends() {
        let words: [(name: String, path: KeyPath<DashboardMarketplaceStrings, (Int, Int) -> String>)] = [
            ("dialogUninstallSelectedInUse", \.dialogUninstallSelectedInUse),
        ]
        for word in words {
            for count in [1, 3] {
                #expect(
                    app[keyPath: word.path](count, count) == package[keyPath: word.path](count, count),
                    "\(word.name) of \(count)"
                )
            }
        }
    }
}
