import Foundation

/// The words of the Marketplace's pages, in English unless the host hands translations in through
/// ``SwiftUICore/EnvironmentValues/dashboardMarketplaceStrings``. A value with arguments is a
/// function of them, in the order they first appear in the frontend's text; "Marketplace" itself is
/// a name that no language translates (`NavigationPages.marketplaceName`).
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key under `ui.panel.marketplace`, `repository.status` apart, which is `standing` here as
/// `repository_status` has the same words. Held by reference, as the pages' other words are.
public final class DashboardMarketplaceStrings {
    public init() {}

    // MARK: Words the server translates

    /// The name of an integration's category by its slug, or of a subcategory by `category.subcategory`
    /// (`component.homeassistant.integration_category.<category>.name` and
    /// `….<category>.subcategory.<subcategory>.name`); `nil` for one without a name, which is not shown.
    public var integrationCategoryName: (String) -> String? = { _ in nil }
    /// How an integration connects, by its slug like `zigbee`
    /// (`component.homeassistant.integration_connectivity.<connectivity>.name`); `nil` for one without
    /// a name, which is not shown.
    public var connectivityName: (String) -> String? = { _ in nil }
    /// The words of an error the Marketplace's integration translates (`translation_key` under
    /// `component.marketplace.exceptions.<key>.message`) with its placeholders filled in.
    public var translatedError: (_ key: String, _ placeholders: [String: String]) -> String? = { _, _ in nil }

    // MARK: Words of other parts of the frontend

    /// `ui.common.add`
    public var add = "Add"
    /// `ui.common.cancel`
    public var cancel = "Cancel"
    /// `ui.common.close`
    public var close = "Close"
    /// `ui.common.menu`
    public var menu = "Menu"
    /// `ui.common.ok`
    public var ok = "OK"
    /// `ui.common.remove`
    public var remove = "Remove"
    /// `ui.common.update`
    public var update = "Update"
    /// `ui.components.subpage-data-table.filters`
    public var filters = "Filters"
    /// `ui.components.subpage-data-table.clear_filter`
    public var clearFilter = "Clear filter"
    /// `ui.components.subpage-data-table.enter_selection_mode`
    public var enterSelectionMode = "Enter selection mode"
    /// `ui.components.subpage-data-table.exit_selection_mode`
    public var exitSelectionMode = "Exit selection mode"
    /// `ui.components.subpage-data-table.select_all`
    public var selectAll = "Select all"
    /// `ui.components.subpage-data-table.select_none`
    public var selectNone = "Select none"

    // MARK: `ui.panel.marketplace`

    /// `ui.panel.marketplace.not_loaded`
    public var notLoaded =
        "The Marketplace is not available. It does not load in recovery mode or when it failed to start, "
            + "check the Home Assistant logs for more information."
    /// `ui.panel.marketplace.load_failed`
    public var loadFailed: (String) -> String = { "The Marketplace could not load its data: \($0)" }

    // MARK: `ui.panel.marketplace.warning`

    /// `ui.panel.marketplace.warning.title`
    public var warningTitle = "Before you install from the Marketplace"
    /// `ui.panel.marketplace.warning.intro`
    public var warningIntro =
        "Marketplace items are made by community contributors and are not reviewed by the Home Assistant "
            + "project. Treat them like plugins for any other software."
    /// `ui.panel.marketplace.warning.risks_title`
    public var warningRisksTitle = "Anything you install can"
    /// `ui.panel.marketplace.warning.mindful_title`
    public var warningMindfulTitle = "So be mindful"
    /// `ui.panel.marketplace.warning.understand`
    public var warningUnderstand = "I understand the risks and agree"
    /// `ui.panel.marketplace.warning.go_back`
    public var warningGoBack = "Go back"
    /// `ui.panel.marketplace.warning.continue`
    public var warningContinue = "Continue"

    // MARK: `ui.panel.marketplace.warning.risks`

    /// `ui.panel.marketplace.warning.risks.access`
    public var warningRisksAccess = "Access and control everything in Home Assistant"
    /// `ui.panel.marketplace.warning.risks.internet`
    public var warningRisksInternet = "Connect to the internet"
    /// `ui.panel.marketplace.warning.risks.data`
    public var warningRisksData = "Share your data with others"
    /// `ui.panel.marketplace.warning.risks.stability`
    public var warningRisksStability = "Slow down or crash Home Assistant"

    // MARK: `ui.panel.marketplace.warning.mindful`

    /// `ui.panel.marketplace.warning.mindful.read`
    public var warningMindfulRead = "Read the documentation and understand what the item changes."
    /// `ui.panel.marketplace.warning.mindful.monitor`
    public var warningMindfulMonitor = "Keep an eye on your system after installing."
    /// `ui.panel.marketplace.warning.mindful.uninstall`
    public var warningMindfulUninstall = "If something goes wrong, uninstall it right away."

    // MARK: `ui.panel.marketplace.common`

    /// `ui.panel.marketplace.common.install`
    public var commonInstall = "Install"
    /// `ui.panel.marketplace.common.learn_more`
    public var commonLearnMore = "Learn more"
    /// `ui.panel.marketplace.common.reload`
    public var commonReload = "Reload"
    /// `ui.panel.marketplace.common.repository`
    public var commonRepository = "Repository"
    /// `ui.panel.marketplace.common.retry`
    public var commonRetry = "Retry"
    /// `ui.panel.marketplace.common.show`
    public var commonShow = "Show details"
    /// `ui.panel.marketplace.common.unknown_error`
    public var commonUnknownError = "Unknown error, check the Home Assistant logs"
    /// `ui.panel.marketplace.common.uninstall`
    public var commonUninstall = "Uninstall"

    // MARK: `ui.panel.marketplace.common.type`

    /// `ui.panel.marketplace.common.type.integration`
    public var commonTypeIntegration = "Integration"
    /// `ui.panel.marketplace.common.type.plugin`
    public var commonTypePlugin = "Dashboard"
    /// `ui.panel.marketplace.common.type.theme`
    public var commonTypeTheme = "Theme"
    /// `ui.panel.marketplace.common.type.template`
    public var commonTypeTemplate = "Template"

    // MARK: `ui.panel.marketplace.dashboard`

    /// `ui.panel.marketplace.dashboard.search`
    public var dashboardSearch: (Int) -> String = { number in
        "Search \(number) \(number == 1 ? "repository" : "repositories")"
    }

    /// `ui.panel.marketplace.dashboard.empty_header`
    public var dashboardEmptyHeader = "Nothing in the Marketplace yet"
    /// `ui.panel.marketplace.dashboard.empty_text`
    public var dashboardEmptyText =
        "The Marketplace gets its list from the community catalog, which could not be reached yet. The list "
            + "shows up here once it loads."
    /// `ui.panel.marketplace.dashboard.no_data`
    public var dashboardNoData = "No repositories matching search and filters"
    /// `ui.panel.marketplace.dashboard.repository_not_found`
    public var dashboardRepositoryNotFound = "Repository not found"

    // MARK: `ui.panel.marketplace.entry`

    /// `ui.panel.marketplace.entry.disabled`
    public var entryDisabled = "The Marketplace is disabled. Enable it on the integration page to use it."
    /// `ui.panel.marketplace.entry.open_integration`
    public var entryOpenIntegration = "Open integration page"
    /// `ui.panel.marketplace.entry.failed`
    public var entryFailed =
        "The Marketplace could not be loaded, check the Home Assistant logs for more information."
    /// `ui.panel.marketplace.entry.failed_reason`
    public var entryFailedReason: (String) -> String = { "The Marketplace could not be loaded: \($0)" }
    /// `ui.panel.marketplace.entry.retrying`
    public var entryRetrying = "The Marketplace could not start yet, retrying in a moment"

    // MARK: `ui.panel.marketplace.github`

    /// `ui.panel.marketplace.github.connect`
    public var githubConnect = "Connect GitHub"
    /// `ui.panel.marketplace.github.add_repository_needs_github`
    public var githubAddRepositoryNeedsGitHub: (String) -> String = {
        "Connect GitHub to add the custom repository \($0), then open the link again."
    }

    /// `ui.panel.marketplace.github.rate_limited_title`
    public var githubRateLimitedTitle = "GitHub limit reached"
    /// `ui.panel.marketplace.github.rate_limited`
    public var githubRateLimited =
        "GitHub limits how often the Marketplace can reach it without a GitHub connection. Try again later, "
            + "or connect GitHub for a higher limit."

    // MARK: `ui.panel.marketplace.column`

    /// `ui.panel.marketplace.column.name`
    public var columnName = "Repository name"
    /// `ui.panel.marketplace.column.downloads`
    public var columnDownloads = "Downloads"
    /// `ui.panel.marketplace.column.stars`
    public var columnStars = "Stars"
    /// `ui.panel.marketplace.column.installed_version`
    public var columnInstalledVersion = "Installed version"
    /// `ui.panel.marketplace.column.available_version`
    public var columnAvailableVersion = "Available version"
    /// `ui.panel.marketplace.column.status`
    public var columnStatus = "Status"
    /// `ui.panel.marketplace.column.type`
    public var columnType = "Type"
    /// `ui.panel.marketplace.column.source`
    public var columnSource = "Source"
    /// `ui.panel.marketplace.column.last_updated`
    public var columnLastUpdated = "Activity"

    // MARK: `ui.panel.marketplace.my`

    /// `ui.panel.marketplace.my.not_supported`
    public var myNotSupported: (String) -> String = {
        "This redirect is not supported. Check the \($0) for the supported redirects and the version they "
            + "were introduced."
    }

    /// `ui.panel.marketplace.my.faq_link`
    public var myFaqLink = "My Home Assistant FAQ"
    /// `ui.panel.marketplace.my.error`
    public var myError = "An unknown error occurred"
    /// `ui.panel.marketplace.my.repository_not_found`
    public var myRepositoryNotFound: (String) -> String = { "Repository \($0) not found" }
    /// `ui.panel.marketplace.my.add_repository_title`
    public var myAddRepositoryTitle = "Add custom repository"
    /// `ui.panel.marketplace.my.add_repository_description`
    public var myAddRepositoryDescription: (String) -> String = {
        "Add the custom repository \($0) to the Marketplace?"
    }

    // MARK: `ui.panel.marketplace.filters`

    /// `ui.panel.marketplace.filters.status`
    public var filtersStatus = "Status"
    /// `ui.panel.marketplace.filters.type`
    public var filtersType = "Type"
    /// `ui.panel.marketplace.filters.source`
    public var filtersSource = "Source"
    /// `ui.panel.marketplace.filters.integration_category`
    public var filtersIntegrationCategory = "Category"
    /// `ui.panel.marketplace.filters.connectivity`
    public var filtersConnectivity = "Connectivity"

    // MARK: `ui.panel.marketplace.dialog_custom_repositories`

    /// `ui.panel.marketplace.dialog_custom_repositories.title`
    public var dialogCustomRepositoriesTitle = "Add from a GitHub link"
    /// `ui.panel.marketplace.dialog_custom_repositories.intro`
    public var dialogCustomRepositoriesIntro =
        "Add something that is not in the Marketplace yet, straight from its page on GitHub. Like everything "
            + "in the Marketplace, it is made by the community and not tested or reviewed by the Home Assistant "
            + "project."
    /// `ui.panel.marketplace.dialog_custom_repositories.link`
    public var dialogCustomRepositoriesLink = "GitHub link"
    /// `ui.panel.marketplace.dialog_custom_repositories.link_helper`
    public var dialogCustomRepositoriesLinkHelper =
        "The address of its page on GitHub, like https://github.com/owner/name"
    /// `ui.panel.marketplace.dialog_custom_repositories.type`
    public var dialogCustomRepositoriesType = "Type"
    /// `ui.panel.marketplace.dialog_custom_repositories.type_helper`
    public var dialogCustomRepositoriesTypeHelper =
        "What it adds to Home Assistant. Its documentation usually says which one it is."
    /// `ui.panel.marketplace.dialog_custom_repositories.type_unknown`
    public var dialogCustomRepositoriesTypeUnknown =
        "Could not tell what this adds to Home Assistant. Pick what it is."
    /// `ui.panel.marketplace.dialog_custom_repositories.type_several`
    public var dialogCustomRepositoriesTypeSeveral = "This holds more than one kind of thing. Pick the one to add."
    /// `ui.panel.marketplace.dialog_custom_repositories.github_needed`
    public var dialogCustomRepositoriesGitHubNeeded =
        "Adding a repository needs a GitHub connection. When you select Add, you are asked to connect GitHub "
            + "first."

    // MARK: `ui.panel.marketplace.custom_repositories`

    /// `ui.panel.marketplace.custom_repositories.title`
    public var customRepositoriesTitle = "Custom repositories"
    /// `ui.panel.marketplace.custom_repositories.no_repositories`
    public var customRepositoriesNoRepositories = "You have not added any repositories from a link yet."
    /// `ui.panel.marketplace.custom_repositories.remove_title`
    public var customRepositoriesRemoveTitle: (String) -> String = { "Remove \($0) from the list?" }
    /// `ui.panel.marketplace.custom_repositories.remove_text`
    public var customRepositoriesRemoveText = "It no longer shows in the Marketplace. You can add it again later."
    /// `ui.panel.marketplace.custom_repositories.remove_installed`
    public var customRepositoriesRemoveInstalled = "Uninstall it first"
    /// `ui.panel.marketplace.custom_repositories.remove_selected_title`
    public var customRepositoriesRemoveSelectedTitle = "Remove selected repositories?"
    /// `ui.panel.marketplace.custom_repositories.remove_selected_text`
    public var customRepositoriesRemoveSelectedText: (Int) -> String = { count in
        count == 1
            ? "The selected repository no longer shows in the Marketplace. You can add it again later."
            : "The \(count) selected repositories no longer show in the Marketplace. You can add them again "
            + "later."
    }

    /// `ui.panel.marketplace.custom_repositories.remove_failed_title`
    public var customRepositoriesRemoveFailedTitle = "Remove failed"
    /// `ui.panel.marketplace.custom_repositories.remove_failed`
    public var customRepositoriesRemoveFailed = "Some repositories could not be removed."

    // MARK: `ui.panel.marketplace.dialog_install`

    /// `ui.panel.marketplace.dialog_install.loading`
    public var dialogInstallLoading = "Loading repository"
    /// `ui.panel.marketplace.dialog_install.already_installing`
    public var dialogInstallAlreadyInstalling = "This is already being installed, hold on."
    /// `ui.panel.marketplace.dialog_install.install_failed`
    public var dialogInstallInstallFailed = "Installation failed. Check the Home Assistant logs for details."
    /// `ui.panel.marketplace.dialog_install.pre_release`
    public var dialogInstallPreRelease = "Pre-release"
    /// `ui.panel.marketplace.dialog_install.release_installed`
    public var dialogInstallReleaseInstalled = "Installed"
    /// `ui.panel.marketplace.dialog_install.release_latest`
    public var dialogInstallReleaseLatest = "Latest"
    /// `ui.panel.marketplace.dialog_install.install_intro`
    public var dialogInstallInstallIntro: (String, String) -> String = { name, version in
        "This installs \(name) version \(version) in Home Assistant."
    }

    /// `ui.panel.marketplace.dialog_install.update_intro`
    public var dialogInstallUpdateIntro: (String, String, String) -> String = { name, installed, version in
        "This updates \(name) from version \(installed) to \(version)."
    }

    /// `ui.panel.marketplace.dialog_install.reinstall_intro`
    public var dialogInstallReinstallIntro: (String, String) -> String = { version, name in
        "This installs version \(version) of \(name) again."
    }

    /// `ui.panel.marketplace.dialog_install.no_releases`
    public var dialogInstallNoReleases = "There are no other versions to choose from."
    /// `ui.panel.marketplace.dialog_install.release`
    public var dialogInstallRelease = "Version"
    /// `ui.panel.marketplace.dialog_install.release_warning`
    public var dialogInstallReleaseWarning = "To go back to an earlier version, restoring a backup is the safer way."
    /// `ui.panel.marketplace.dialog_install.older_version_hint`
    public var dialogInstallOlderVersionHint = "An earlier version may still work, select one below."
    /// `ui.panel.marketplace.dialog_install.restart`
    public var dialogInstallRestart = "Home Assistant needs a restart to start using the new version."
    /// `ui.panel.marketplace.dialog_install.lovelace_instruction`
    public var dialogInstallLovelaceInstruction =
        "Your dashboard resources are managed in YAML, so add this resource to your configuration after the "
            + "installation:"
    /// `ui.panel.marketplace.dialog_install.releases_failed`
    public var dialogInstallReleasesFailed = "Could not load the versions."
    /// `ui.panel.marketplace.dialog_install.new_install_title`
    public var dialogInstallNewInstallTitle = "You install this at your own risk"
    /// `ui.panel.marketplace.dialog_install.new_install_warning`
    public var dialogInstallNewInstallWarning: (String, String) -> String = { repository, authors in
        "\(repository) is made by \(authors). It is not reviewed or supported by the Home Assistant project."
    }

    /// `ui.panel.marketplace.dialog_install.replaces_built_in_title`
    public var dialogInstallReplacesBuiltInTitle: (String) -> String = {
        "This replaces the built-in \($0) integration"
    }

    /// `ui.panel.marketplace.dialog_install.replaces_built_in_warning`
    public var dialogInstallReplacesBuiltInWarning: (String, String) -> String = { repository, domain in
        "\(repository) uses the \(domain) domain, which belongs to an integration that comes with Home "
            + "Assistant. After a restart, Home Assistant loads this one instead of the built-in integration, "
            + "for everything you set up with it. Devices and services you already set up may stop working. "
            + "Fixes and improvements to the built-in integration no longer reach you with Home Assistant "
            + "updates, and the Home Assistant project cannot help with problems it causes. To go back to the "
            + "built-in integration, uninstall it and restart Home Assistant."
    }

    /// `ui.panel.marketplace.dialog_install.replaces_built_in_confirm`
    public var dialogInstallReplacesBuiltInConfirm = "I understand this replaces the built-in integration"
    /// `ui.panel.marketplace.dialog_install.installed_title`
    public var dialogInstallInstalledTitle: (String) -> String = { "\($0) is installed" }
    /// `ui.panel.marketplace.dialog_install.installed_without_set_up`
    public var dialogInstallInstalledWithoutSetUp: (String) -> String = {
        "\($0) is not set up from the user interface. Its documentation explains how to set it up and use "
            + "it. Home Assistant loads it after a restart."
    }

    /// `ui.panel.marketplace.dialog_install.view_documentation`
    public var dialogInstallViewDocumentation = "View documentation"

    // MARK: `ui.panel.marketplace.discover`

    /// `ui.panel.marketplace.discover.title`
    public var discoverTitle = "Make Home Assistant yours"
    /// `ui.panel.marketplace.discover.intro`
    public var discoverIntro =
        "Made by people in the community and shared with everyone. Here are some to start with, or browse "
            + "everything."
    /// `ui.panel.marketplace.discover.popular`
    public var discoverPopular = "Popular"
    /// `ui.panel.marketplace.discover.updated`
    public var discoverUpdated = "Recently updated"
    /// `ui.panel.marketplace.discover.see_all`
    public var discoverSeeAll = "See all"

    // MARK: `ui.panel.marketplace.tabs`

    /// `ui.panel.marketplace.tabs.discover`
    public var tabsDiscover = "Discover"
    /// `ui.panel.marketplace.tabs.browse`
    public var tabsBrowse = "Browse"
    /// `ui.panel.marketplace.tabs.installed`
    public var tabsInstalled = "Installed"
    /// `ui.panel.marketplace.tabs.updates`
    public var tabsUpdates: (Int) -> String = { count in
        count == 1
            ? "\(count) update"
            : "\(count) updates"
    }

    /// `ui.panel.marketplace.tabs.add_from_link`
    public var tabsAddFromLink = "Add from link"

    // MARK: `ui.panel.marketplace.repository`

    /// `ui.panel.marketplace.repository.version_installed`
    public var repositoryVersionInstalled: (String) -> String = { "Version \($0) installed" }
    /// `ui.panel.marketplace.repository.version_update`
    public var repositoryVersionUpdate: (String, String) -> String = { installed, version in
        "Version \(installed) installed, \(version) available"
    }

    /// `ui.panel.marketplace.repository.version_skipped`
    public var repositoryVersionSkipped: (String, String) -> String = { installed, version in
        "Version \(installed) installed, \(version) skipped"
    }

    /// `ui.panel.marketplace.repository.requires_homeassistant`
    public var repositoryRequiresHomeassistant: (String) -> String = {
        "The newest version needs Home Assistant \($0) or newer."
    }

    /// `ui.panel.marketplace.repository.requires_newer_homeassistant`
    public var repositoryRequiresNewerHomeassistant = "The newest version needs a newer version of Home Assistant."
    /// `ui.panel.marketplace.repository.earlier_version_hint`
    public var repositoryEarlierVersionHint =
        "Update Home Assistant, or select an earlier version with Install another version in the menu."

    // MARK: `ui.panel.marketplace.repository.status`

    /// `ui.panel.marketplace.repository.status.not_installed`
    public var standingNotInstalled = "Not installed"
    /// `ui.panel.marketplace.repository.status.available`
    public var standingAvailable: (String) -> String = { "Version \($0) is available to install." }
    /// `ui.panel.marketplace.repository.status.update_available`
    public var standingUpdateAvailable = "Update available"
    /// `ui.panel.marketplace.repository.status.pending_restart`
    public var standingPendingRestart = "Restart required"

    // MARK: `ui.panel.marketplace.repository.community`

    /// `ui.panel.marketplace.repository.community.title`
    public var repositoryCommunityTitle = "Made by the community"
    /// `ui.panel.marketplace.repository.community.made_by`
    public var repositoryCommunityMadeBy: (String, Int) -> String = { authors, count in
        let countText = count == 1
            ? "one of the many people"
            : "some of the many people"
        return "Made by \(authors), \(countText) sharing their work with the Home Assistant community. It is "
            + "not tested or reviewed by the Home Assistant project."
    }

    /// `ui.panel.marketplace.repository.community.made_by_community`
    public var repositoryCommunityMadeByCommunity =
        "Made by one of the many people sharing their work with the Home Assistant community. It is not "
            + "tested or reviewed by the Home Assistant project."
    /// `ui.panel.marketplace.repository.community.last_change`
    public var repositoryCommunityLastChange: (String) -> String = { "Last change on GitHub \($0)" }
    /// `ui.panel.marketplace.repository.community.downloads`
    public var repositoryCommunityDownloads: (Int, String) -> String = { number, count in
        number == 1
            ? "Downloaded \(count) time"
            : "Downloaded \(count) times"
    }

    /// `ui.panel.marketplace.repository.community.stars`
    public var repositoryCommunityStars: (Int, String) -> String = { number, count in
        number == 1
            ? "\(count) star on GitHub"
            : "\(count) stars on GitHub"
    }

    /// `ui.panel.marketplace.repository.community.open_issues_and_prs`
    public var repositoryCommunityOpenIssuesAndPrs: (Int, String) -> String = { number, count in
        number == 1
            ? "\(count) open issue or pull request on GitHub"
            : "\(count) open issues and pull requests on GitHub"
    }

    /// `ui.panel.marketplace.repository.community.no_open_issues_and_prs`
    public var repositoryCommunityNoOpenIssuesAndPrs = "No open issues or pull requests on GitHub"

    // MARK: `ui.panel.marketplace.repository.details`

    /// `ui.panel.marketplace.repository.details.requires`
    public var repositoryDetailsRequires: (String) -> String = { "Requires Home Assistant \($0) or newer" }
    /// `ui.panel.marketplace.repository.details.pre_releases_included`
    public var repositoryDetailsPreReleasesIncluded = "Pre-releases included"
    /// `ui.panel.marketplace.repository.details.source_code`
    public var repositoryDetailsSourceCode = "View source code"
    /// `ui.panel.marketplace.repository.details.issue_tracker`
    public var repositoryDetailsIssueTracker = "Issue tracker"

    // MARK: `ui.panel.marketplace.repository.next_step`

    /// `ui.panel.marketplace.repository.next_step.restart`
    public var repositoryNextStepRestart: (String) -> String = {
        "Home Assistant needs a restart to start using \($0)."
    }

    /// `ui.panel.marketplace.repository.next_step.restart_button`
    public var repositoryNextStepRestartButton = "Restart Home Assistant"
    /// `ui.panel.marketplace.repository.next_step.integration_set_up`
    public var repositoryNextStepIntegrationSetUp: (String) -> String = { "\($0) is installed and set up." }
    /// `ui.panel.marketplace.repository.next_step.open_integration`
    public var repositoryNextStepOpenIntegration = "Open integration"
    /// `ui.panel.marketplace.repository.next_step.integration_to_set_up`
    public var repositoryNextStepIntegrationToSetUp: (String) -> String = {
        "\($0) is installed. Set it up to start using it."
    }

    /// `ui.panel.marketplace.repository.next_step.set_up`
    public var repositoryNextStepSetUp = "Set up"
    /// `ui.panel.marketplace.repository.next_step.integration_without_set_up`
    public var repositoryNextStepIntegrationWithoutSetUp: (String) -> String = {
        "\($0) is installed. It is not set up from the user interface, its documentation explains how to set "
            + "it up and use it."
    }

    /// `ui.panel.marketplace.repository.next_step.plugin`
    public var repositoryNextStepPlugin: (String) -> String = {
        "\($0) is installed and added to your dashboard resources. Add it to a dashboard from the dashboard "
            + "editor."
    }

    /// `ui.panel.marketplace.repository.next_step.theme`
    public var repositoryNextStepTheme: (String) -> String = {
        "\($0) is installed. Select it in your profile to use it."
    }

    /// `ui.panel.marketplace.repository.next_step.open_profile`
    public var repositoryNextStepOpenProfile = "Open profile"
    /// `ui.panel.marketplace.repository.next_step.template`
    public var repositoryNextStepTemplate: (String) -> String = {
        "\($0) is installed. Its documentation explains how to use it in your templates."
    }

    // MARK: `ui.panel.marketplace.repository_menu`

    /// `ui.panel.marketplace.repository_menu.dismiss_new`
    public var repositoryMenuDismissNew = "Dismiss new"
    /// `ui.panel.marketplace.repository_menu.exclude_pre_releases`
    public var repositoryMenuExcludePreReleases = "Exclude pre-releases"
    /// `ui.panel.marketplace.repository_menu.include_pre_releases`
    public var repositoryMenuIncludePreReleases = "Include pre-releases"
    /// `ui.panel.marketplace.repository_menu.issue_tracker`
    public var repositoryMenuIssueTracker = "Issue tracker"
    /// `ui.panel.marketplace.repository_menu.install_other_version`
    public var repositoryMenuInstallOtherVersion = "Install another version"
    /// `ui.panel.marketplace.repository_menu.reinstall`
    public var repositoryMenuReinstall = "Reinstall"
    /// `ui.panel.marketplace.repository_menu.update_information`
    public var repositoryMenuUpdateInformation = "Refresh information"

    // MARK: `ui.panel.marketplace.repository_source`

    /// `ui.panel.marketplace.repository_source.catalog`
    public var repositorySourceCatalog = "Community catalog"
    /// `ui.panel.marketplace.repository_source.custom`
    public var repositorySourceCustom = "Custom repositories"

    // MARK: `ui.panel.marketplace.repository_status`

    /// `ui.panel.marketplace.repository_status.pending-restart`
    public var repositoryStatusPendingRestart = "Restart required"
    /// `ui.panel.marketplace.repository_status.pending-upgrade`
    public var repositoryStatusPendingUpgrade = "Update available"
    /// `ui.panel.marketplace.repository_status.installed`
    public var repositoryStatusInstalled = "Installed"
    /// `ui.panel.marketplace.repository_status.new`
    public var repositoryStatusNew = "New"
    /// `ui.panel.marketplace.repository_status.default`
    public var repositoryStatusDefault = "Available"
    /// `ui.panel.marketplace.repository_status.update_skipped`
    public var repositoryStatusUpdateSkipped = "Update skipped"

    // MARK: `ui.panel.marketplace.menu`

    /// `ui.panel.marketplace.menu.custom_repositories`
    public var menuCustomRepositories = "Custom repositories"
    /// `ui.panel.marketplace.menu.dismiss`
    public var menuDismiss = "Dismiss new repositories"
    /// `ui.panel.marketplace.menu.documentation`
    public var menuDocumentation = "Documentation"
    /// `ui.panel.marketplace.menu.download_source`
    public var menuDownloadSource = "Download source"

    // MARK: `ui.panel.marketplace.dialog.error`

    /// `ui.panel.marketplace.dialog.error.title`
    public var dialogErrorTitle = "Error"

    // MARK: `ui.panel.marketplace.dialog.dismiss_new`

    /// `ui.panel.marketplace.dialog.dismiss_new.title`
    public var dialogDismissNewTitle = "Dismiss new repositories?"
    /// `ui.panel.marketplace.dialog.dismiss_new.text`
    public var dialogDismissNewText: (Int) -> String = { count in
        count == 1
            ? "The new repository will no longer be marked as new."
            : "The \(count) new repositories will no longer be marked as new."
    }

    /// `ui.panel.marketplace.dialog.dismiss_new.confirm`
    public var dialogDismissNewConfirm = "Dismiss"

    // MARK: `ui.panel.marketplace.dialog.reload`

    /// `ui.panel.marketplace.dialog.reload.description`
    public var dialogReloadDescription = "You need to reload your browser for the updated resources to be used."
    /// `ui.panel.marketplace.dialog.reload.confirm`
    public var dialogReloadConfirm = "Do you want to do that now?"

    // MARK: `ui.panel.marketplace.dialog.include_pre_releases`

    /// `ui.panel.marketplace.dialog.include_pre_releases.title`
    public var dialogIncludePreReleasesTitle: (String) -> String = { "Include pre-releases of \($0)?" }
    /// `ui.panel.marketplace.dialog.include_pre_releases.text`
    public var dialogIncludePreReleasesText =
        "Updates will include versions marked as pre-release on GitHub, such as betas and release "
            + "candidates. They are for testers and can contain unstable changes. If you exclude them again "
            + "later, an installed pre-release stays until a newer stable version is out."
    /// `ui.panel.marketplace.dialog.include_pre_releases.confirm`
    public var dialogIncludePreReleasesConfirm = "Include"

    // MARK: `ui.panel.marketplace.dialog.uninstall`

    /// `ui.panel.marketplace.dialog.uninstall.title`
    public var dialogUninstallTitle: (String) -> String = { "Uninstall \($0)?" }
    /// `ui.panel.marketplace.dialog.uninstall.message`
    public var dialogUninstallMessage = "This removes the files the Marketplace installed for it."
    /// `ui.panel.marketplace.dialog.uninstall.selected_title`
    public var dialogUninstallSelectedTitle = "Uninstall selected repositories?"
    /// `ui.panel.marketplace.dialog.uninstall.selected`
    public var dialogUninstallSelected: (Int) -> String = { count in
        count == 1
            ? "The selected repository will be uninstalled. This removes the files the Marketplace installed "
            + "for it."
            : "The \(count) selected repositories will be uninstalled. This removes the files the Marketplace "
            + "installed for them."
    }

    /// `ui.panel.marketplace.dialog.uninstall.selected_in_use`
    public var dialogUninstallSelectedInUse: (Int, Int) -> String = { count, inUse in
        let countText = count == 1
            ? "The selected repository"
            : "The \(count) selected repositories"
        let inUseText = inUse == 1
            ? "The setup of one of them"
            : "The setups of \(inUse) of them"
        return "\(countText) will be uninstalled. \(inUseText) will be deleted with their devices and entities. "
            + "This cannot be undone."
    }

    /// `ui.panel.marketplace.dialog.uninstall.check_failed_title`
    public var dialogUninstallCheckFailedTitle = "Unable to check repositories"
    /// `ui.panel.marketplace.dialog.uninstall.check_failed`
    public var dialogUninstallCheckFailed = "The setups of some selected repositories could not be verified."
    /// `ui.panel.marketplace.dialog.uninstall.failed_title`
    public var dialogUninstallFailedTitle = "Uninstall failed"
    /// `ui.panel.marketplace.dialog.uninstall.failed`
    public var dialogUninstallFailed = "Some repositories could not be uninstalled."

    // MARK: `ui.panel.marketplace.dialog.disabled`

    /// `ui.panel.marketplace.dialog.disabled.title`
    public var dialogDisabledTitle = "The Marketplace is disabled"

    // MARK: `ui.panel.marketplace.dialog.disabled.reason`

    /// `ui.panel.marketplace.dialog.disabled.reason.invalid_token`
    public var dialogDisabledReasonInvalidToken =
        "The GitHub connection no longer works. Reconfigure the Marketplace integration to connect GitHub "
            + "again."
    /// `ui.panel.marketplace.dialog.disabled.reason.rate_limit`
    public var dialogDisabledReasonRateLimit =
        "The GitHub API rate limit has been reached. The Marketplace works again once the limit resets."
    /// `ui.panel.marketplace.dialog.disabled.reason.removed`
    public var dialogDisabledReasonRemoved = "The Marketplace integration has been removed."
    /// `ui.panel.marketplace.dialog.disabled.reason.unknown`
    public var dialogDisabledReasonUnknown =
        "The Marketplace is unavailable, check the Home Assistant logs for more information."

    // MARK: `ui.panel.marketplace.dialog.in_use`

    /// `ui.panel.marketplace.dialog.in_use.title`
    public var dialogInUseTitle: (String) -> String = { "\($0) is in use" }
    /// `ui.panel.marketplace.dialog.in_use.message`
    public var dialogInUseMessage: (String) -> String = {
        "\($0) is still set up, and that setup runs on the files the Marketplace installed. Without them it "
            + "would fail to load and leave its devices and entities behind. Delete it first, or let the "
            + "Marketplace delete it and uninstall \($0) for you."
    }

    /// `ui.panel.marketplace.dialog.in_use.ignored`
    public var dialogInUseIgnored = "Ignored"
    /// `ui.panel.marketplace.dialog.in_use.view_integration`
    public var dialogInUseViewIntegration = "View integration"
    /// `ui.panel.marketplace.dialog.in_use.delete_and_uninstall`
    public var dialogInUseDeleteAndUninstall = "Delete and uninstall"
    /// `ui.panel.marketplace.dialog.in_use.confirm_title`
    public var dialogInUseConfirmTitle: (String) -> String = { "Delete and uninstall \($0)?" }
    /// `ui.panel.marketplace.dialog.in_use.confirm_message`
    public var dialogInUseConfirmMessage: (Int, String) -> String = { count, name in
        let countText = count == 1
            ? "its entry"
            : "its \(count) entries"
        return "This deletes \(countText) with their devices and entities, and uninstalls \(name). This cannot "
            + "be undone."
    }

    // MARK: `ui.panel.config.integrations.config_entry.marketplace_uninstall`

    /// `ui.panel.config.integrations.config_entry.marketplace_uninstall.title`
    public var offerUninstallTitle: (String) -> String = { "Also uninstall \($0)?" }
    /// `ui.panel.config.integrations.config_entry.marketplace_uninstall.text`
    public var offerUninstallText: (String) -> String = {
        "\($0) came from the Marketplace. Its files stay on your system, and the Marketplace keeps checking "
            + "for updates until you uninstall it."
    }

    /// `ui.panel.config.integrations.config_entry.marketplace_uninstall.confirm`
    public var offerUninstallConfirm = "Uninstall"
    /// `ui.panel.config.integrations.config_entry.marketplace_uninstall.dismiss`
    public var offerUninstallDismiss = "Keep"
    /// `ui.panel.config.integrations.config_entry.marketplace_uninstall.failed`
    public var offerUninstallFailed = "Uninstall failed. Check the Home Assistant logs for details."
}
