import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Apps

extension DashboardAppsStrings {
    /// The Apps pages' words in the user's language, from the app's translations. They are read
    /// once: every page drawn asks for them.
    @MainActor static let app: DashboardAppsStrings = translated()

    @MainActor
    private static func translated() -> DashboardAppsStrings {
        let strings = DashboardAppsStrings()
        strings.settingsDescription = FrontendStrings.uiPanelConfigDashboardAppsSecondary
        strings.update = FrontendStrings.uiCommonUpdate
        strings.menu = FrontendStrings.uiCommonMenu
        strings.save = FrontendStrings.uiCommonSave
        strings.reset = FrontendStrings.uiCommonReset
        strings.supervisorLogs = FrontendStrings.uiPanelConfigLogsSupervisorLogs
        strings.learnMore = FrontendStrings.uiPanelConfigCommonLearnMore
        strings.failedToLoad = Words.failedToLoad
        strings.caption = FrontendStrings.uiPanelConfigAppsCaption
        strings.description = FrontendStrings.uiPanelConfigAppsDescription
        strings.errorLoading = FrontendStrings.uiPanelConfigAppsErrorLoading
        strings.infoWhatIsAnApp = FrontendStrings.uiPanelConfigAppsInfoWhatIsAnApp
        strings.infoWhatIsAnAppDescription = FrontendStrings.uiPanelConfigAppsInfoWhatIsAnAppDescription
        strings.infoWhyNotAvailable = FrontendStrings.uiPanelConfigAppsInfoWhyNotAvailable
        strings.infoInstallationHint = FrontendStrings.uiPanelConfigAppsInfoInstallationHint
        strings.infoLearnMore = FrontendStrings.uiPanelConfigAppsInfoLearnMore
        strings.infoDismiss = FrontendStrings.uiPanelConfigAppsInfoDismiss
        strings.stateUpdateAvailable = FrontendStrings.uiPanelConfigAppsStateUpdateAvailable
        strings.stateUpdating = FrontendStrings.uiPanelConfigAppsStateUpdating
        strings.stateInstalling = FrontendStrings.uiPanelConfigAppsStateInstalling
        strings.stateUninstalling = FrontendStrings.uiPanelConfigAppsStateUninstalling
        strings.stateInstalled = FrontendStrings.uiPanelConfigAppsStateInstalled
        strings.stateNotInstalled = FrontendStrings.uiPanelConfigAppsStateNotInstalled
        strings.stateNotAvailable = FrontendStrings.uiPanelConfigAppsStateNotAvailable
        strings.installedSearch = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsInstalledSearch,
            ["number": $0]
        ) }
        strings.installedEmptyHeader = FrontendStrings.uiPanelConfigAppsInstalledEmptyHeader
        strings.installedEmptyText = FrontendStrings.uiPanelConfigAppsInstalledEmptyText
        strings.installedNoResults = FrontendStrings.uiPanelConfigAppsInstalledNoResults
        strings.installedAddApp = FrontendStrings.uiPanelConfigAppsInstalledAddApp
        strings.installedAppStopped = FrontendStrings.uiPanelConfigAppsInstalledAppStopped
        strings.installedAppUpdateAvailable = FrontendStrings.uiPanelConfigAppsInstalledAppUpdateAvailable
        strings.installedAppRunning = FrontendStrings.uiPanelConfigAppsInstalledAppRunning
        strings.storeTitle = FrontendStrings.uiPanelConfigAppsStoreTitle
        strings.storeCheckUpdates = FrontendStrings.uiPanelConfigAppsStoreCheckUpdates
        strings.storeCheckingUpdates = FrontendStrings.uiPanelConfigAppsStoreCheckingUpdates
        strings.storeUpdatesAvailable = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsStoreUpdatesAvailable,
            ["count": $0]
        ) }
        strings.storeNoUpdates = FrontendStrings.uiPanelConfigAppsStoreNoUpdates
        strings.storeRepositories = FrontendStrings.uiPanelConfigAppsStoreRepositories
        strings.storeRegistries = FrontendStrings.uiPanelConfigAppsStoreRegistries
        strings.storeNoResultsFound = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsStoreNoResultsFound,
            ["repository": $0]
        ) }
        strings.repositoriesMaintainer = FrontendStrings.uiPanelConfigAppsRepositoriesMaintainer
        strings.repositoriesUrl = FrontendStrings.uiPanelConfigAppsRepositoriesUrl
        strings.repositoriesConfirmRemove = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsRepositoriesConfirmRemove,
            ["name": $0]
        ) }
        strings.repositoriesAddTitle = FrontendStrings.uiPanelConfigAppsRepositoriesAddTitle
        strings.repositoriesAdd = FrontendStrings.uiPanelConfigAppsRepositoriesAdd
        strings.repositoriesRemove = FrontendStrings.uiPanelConfigAppsRepositoriesRemove
        strings.repositoriesUsed = FrontendStrings.uiPanelConfigAppsRepositoriesUsed
        strings.repositoriesNoRepositories = FrontendStrings.uiPanelConfigAppsRepositoriesNoRepositories
        strings.registriesAddTitle = FrontendStrings.uiPanelConfigAppsRegistriesAddTitle
        strings.registriesAdd = FrontendStrings.uiPanelConfigAppsRegistriesAdd
        strings.registriesUsername = FrontendStrings.uiPanelConfigAppsRegistriesUsername
        strings.registriesRemove = FrontendStrings.uiPanelConfigAppsRegistriesRemove
        strings.registriesConfirmRemove = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsRegistriesConfirmRemove,
            ["name": $0]
        ) }
        strings.registriesNoRegistries = FrontendStrings.uiPanelConfigAppsRegistriesNoRegistries
        strings.registriesFailedToAdd = FrontendStrings.uiPanelConfigAppsRegistriesFailedToAdd
        strings.registriesFailedToRemove = FrontendStrings.uiPanelConfigAppsRegistriesFailedToRemove
        strings.registriesRegistry = FrontendStrings.uiPanelConfigAppsRegistriesRegistry
        strings.registriesPassword = FrontendStrings.uiPanelConfigAppsRegistriesPassword
        strings.myAddRepositoryTitle = FrontendStrings.uiPanelConfigAppsMyAddRepositoryTitle
        strings.myAddRepositoryDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsMyAddRepositoryDescription,
            ["repository": $0]
        ) }
        strings.myAddRepositoryStoreDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsMyAddRepositoryStoreDescription,
            ["repository": $0]
        ) }
        strings.myErrorRepositoryNotFound = FrontendStrings.uiPanelConfigAppsMyErrorRepositoryNotFound
        strings.panelInfo = FrontendStrings.uiPanelConfigAppsPanelInfo
        strings.panelDocumentation = FrontendStrings.uiPanelConfigAppsPanelDocumentation
        strings.panelConfiguration = FrontendStrings.uiPanelConfigAppsPanelConfiguration
        strings.panelLog = FrontendStrings.uiPanelConfigAppsPanelLog
        strings.dashboardCpuUsage = FrontendStrings.uiPanelConfigAppsDashboardCpuUsage
        strings.dashboardRamUsage = FrontendStrings.uiPanelConfigAppsDashboardRamUsage
        strings.dashboardControls = FrontendStrings.uiPanelConfigAppsDashboardControls
        strings.dashboardAppRunning = FrontendStrings.uiPanelConfigAppsDashboardAppRunning
        strings.dashboardAppStopped = FrontendStrings.uiPanelConfigAppsDashboardAppStopped
        strings.dashboardCurrentVersion = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardCurrentVersion,
            ["version": $0]
        ) }
        strings.dashboardChangelog = FrontendStrings.uiPanelConfigAppsDashboardChangelog
        strings.dashboardHostname = FrontendStrings.uiPanelConfigAppsDashboardHostname
        strings.dashboardVisitAppPage = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardVisitAppPage,
            ["name": $0]
        ) }
        strings.dashboardStart = FrontendStrings.uiPanelConfigAppsDashboardStart
        strings.dashboardStop = FrontendStrings.uiPanelConfigAppsDashboardStop
        strings.dashboardRestart = FrontendStrings.uiPanelConfigAppsDashboardRestart
        strings.dashboardRebuild = FrontendStrings.uiPanelConfigAppsDashboardRebuild
        strings.dashboardUninstall = FrontendStrings.uiPanelConfigAppsDashboardUninstall
        strings.dashboardInstall = FrontendStrings.uiPanelConfigAppsDashboardInstall
        strings.dashboardOpenWebUi = FrontendStrings.uiPanelConfigAppsDashboardOpenWebUi
        strings.dashboardFailedToSave = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardFailedToSave,
            ["error": $0]
        ) }
        strings.dashboardFailedToReset = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardFailedToReset,
            ["error": $0]
        ) }
        strings.dashboardFailedToRestart = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardFailedToRestart,
            ["name": $0]
        ) }
        strings.dashboardUninstalling = FrontendStrings.uiPanelConfigAppsDashboardUninstalling
        strings.dashboardProtectionModeTitle = FrontendStrings.uiPanelConfigAppsDashboardProtectionModeTitle
        strings.dashboardProtectionModeContent = FrontendStrings.uiPanelConfigAppsDashboardProtectionModeContent
        strings.dashboardProtectionModeEnable = FrontendStrings.uiPanelConfigAppsDashboardProtectionModeEnable
        strings.dashboardSystemManagedTitle = FrontendStrings.uiPanelConfigAppsDashboardSystemManagedTitle
        strings.dashboardSystemManagedDescription = FrontendStrings.uiPanelConfigAppsDashboardSystemManagedDescription
        strings.dashboardSystemManagedTakeControl = FrontendStrings.uiPanelConfigAppsDashboardSystemManagedTakeControl
        strings.dashboardSystemManagedBadge = FrontendStrings.uiPanelConfigAppsDashboardSystemManagedBadge
        strings.dashboardOptionBootTitle = FrontendStrings.uiPanelConfigAppsDashboardOptionBootTitle
        strings.dashboardOptionBootDescription = FrontendStrings.uiPanelConfigAppsDashboardOptionBootDescription
        strings.dashboardOptionWatchdogTitle = FrontendStrings.uiPanelConfigAppsDashboardOptionWatchdogTitle
        strings.dashboardOptionWatchdogDescription = FrontendStrings.uiPanelConfigAppsDashboardOptionWatchdogDescription
        strings.dashboardOptionAutoUpdateTitle = FrontendStrings.uiPanelConfigAppsDashboardOptionAutoUpdateTitle
        strings.dashboardOptionAutoUpdateDescription = FrontendStrings
            .uiPanelConfigAppsDashboardOptionAutoUpdateDescription
        strings.dashboardOptionIngressPanelTitle = FrontendStrings.uiPanelConfigAppsDashboardOptionIngressPanelTitle
        strings.dashboardOptionIngressPanelDescription = FrontendStrings
            .uiPanelConfigAppsDashboardOptionIngressPanelDescription
        strings.dashboardOptionProtectedTitle = FrontendStrings.uiPanelConfigAppsDashboardOptionProtectedTitle
        strings.dashboardOptionProtectedDescription = FrontendStrings
            .uiPanelConfigAppsDashboardOptionProtectedDescription
        strings.dashboardCapabilityStagesExperimental = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityStagesExperimental
        strings.dashboardCapabilityStagesDeprecated = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityStagesDeprecated
        strings.dashboardCapabilityStateStarted = FrontendStrings.uiPanelConfigAppsDashboardCapabilityStateStarted
        strings.dashboardCapabilityStateStopped = FrontendStrings.uiPanelConfigAppsDashboardCapabilityStateStopped
        strings.dashboardCapabilityStateError = FrontendStrings.uiPanelConfigAppsDashboardCapabilityStateError
        strings.dashboardCapabilityStateStartup = FrontendStrings.uiPanelConfigAppsDashboardCapabilityStateStartup
        strings.dashboardCapabilityStateUnknown = FrontendStrings.uiPanelConfigAppsDashboardCapabilityStateUnknown
        strings.dashboardCapabilityLabelRating = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelRating
        strings.dashboardCapabilityLabelHost = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelHost
        strings.dashboardCapabilityLabelHardware = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelHardware
        strings.dashboardCapabilityLabelCore = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelCore
        strings.dashboardCapabilityLabelDocker = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelDocker
        strings.dashboardCapabilityLabelHostPid = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelHostPid
        strings.dashboardCapabilityLabelApparmor = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelApparmor
        strings.dashboardCapabilityLabelAuth = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelAuth
        strings.dashboardCapabilityLabelIngress = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelIngress
        strings.dashboardCapabilityLabelSigned = FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelSigned
        strings.dashboardCapabilityRoleManager = FrontendStrings.uiPanelConfigAppsDashboardCapabilityRoleManager
        strings.dashboardCapabilityRoleDefault = FrontendStrings.uiPanelConfigAppsDashboardCapabilityRoleDefault
        strings.dashboardCapabilityRoleHomeassistant = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityRoleHomeassistant
        strings.dashboardCapabilityRoleBackup = FrontendStrings.uiPanelConfigAppsDashboardCapabilityRoleBackup
        strings.dashboardCapabilityRoleAdmin = FrontendStrings.uiPanelConfigAppsDashboardCapabilityRoleAdmin
        strings.dashboardCapabilityStageTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityStageTitle
        strings.dashboardCapabilityStageDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityStageDescription
        strings.dashboardCapabilityRatingTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityRatingTitle
        strings.dashboardCapabilityRatingDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardCapabilityRatingDescription,
            ["max": $0]
        ) }
        strings.dashboardCapabilityHostNetworkTitle = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityHostNetworkTitle
        strings.dashboardCapabilityHostNetworkDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityHostNetworkDescription
        strings.dashboardCapabilityFullAccessTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityFullAccessTitle
        strings.dashboardCapabilityFullAccessDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityFullAccessDescription
        strings.dashboardCapabilityHomeassistantApiTitle = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityHomeassistantApiTitle
        strings.dashboardCapabilityHomeassistantApiDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityHomeassistantApiDescription
        strings.dashboardCapabilityHassioApiTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityHassioApiTitle
        strings.dashboardCapabilityHassioApiDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityHassioApiDescription
        strings.dashboardCapabilityDockerApiTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityDockerApiTitle
        strings.dashboardCapabilityDockerApiDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityDockerApiDescription
        strings.dashboardCapabilityHostPidTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityHostPidTitle
        strings.dashboardCapabilityHostPidDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityHostPidDescription
        strings.dashboardCapabilityApparmorTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityApparmorTitle
        strings.dashboardCapabilityApparmorDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityApparmorDescription
        strings.dashboardCapabilityAuthApiTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityAuthApiTitle
        strings.dashboardCapabilityAuthApiDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityAuthApiDescription
        strings.dashboardCapabilityIngressTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilityIngressTitle
        strings.dashboardCapabilityIngressDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilityIngressDescription
        strings.dashboardCapabilitySignedTitle = FrontendStrings.uiPanelConfigAppsDashboardCapabilitySignedTitle
        strings.dashboardCapabilitySignedDescription = FrontendStrings
            .uiPanelConfigAppsDashboardCapabilitySignedDescription
        strings.dashboardActionErrorInstall = FrontendStrings.uiPanelConfigAppsDashboardActionErrorInstall
        strings.dashboardActionErrorStart = FrontendStrings.uiPanelConfigAppsDashboardActionErrorStart
        strings.dashboardActionErrorStop = FrontendStrings.uiPanelConfigAppsDashboardActionErrorStop
        strings.dashboardActionErrorRestart = FrontendStrings.uiPanelConfigAppsDashboardActionErrorRestart
        strings.dashboardActionErrorRebuild = FrontendStrings.uiPanelConfigAppsDashboardActionErrorRebuild
        strings.dashboardActionErrorUninstall = FrontendStrings.uiPanelConfigAppsDashboardActionErrorUninstall
        strings.dashboardActionErrorGetChangelog = FrontendStrings.uiPanelConfigAppsDashboardActionErrorGetChangelog
        strings.dashboardActionErrorStartInvalidConfig = FrontendStrings
            .uiPanelConfigAppsDashboardActionErrorStartInvalidConfig
        strings.dashboardActionErrorGoToConfig = FrontendStrings.uiPanelConfigAppsDashboardActionErrorGoToConfig
        strings.dashboardActionErrorValidateConfig = FrontendStrings.uiPanelConfigAppsDashboardActionErrorValidateConfig
        strings.dashboardActionErrorViewSupervisorLogs = FrontendStrings
            .uiPanelConfigAppsDashboardActionErrorViewSupervisorLogs
        strings.dashboardUninstallDialogTitle = FrontendStrings.uiPanelConfigAppsDashboardUninstallDialogTitle
        strings.dashboardUninstallDialogText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardUninstallDialogText,
            ["name": $0]
        ) }
        strings.dashboardUninstallDialogRemoveConfig = FrontendStrings
            .uiPanelConfigAppsDashboardUninstallDialogRemoveConfig
        strings.dashboardUninstallDialogUninstall = FrontendStrings.uiPanelConfigAppsDashboardUninstallDialogUninstall
        strings.dashboardRestartDialogTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardRestartDialogTitle,
            ["name": $0]
        ) }
        strings.dashboardRestartDialogText = FrontendStrings.uiPanelConfigAppsDashboardRestartDialogText
        strings.dashboardRestartDialogRestart = FrontendStrings.uiPanelConfigAppsDashboardRestartDialogRestart
        strings.dashboardUpdateAvailableUpdateName = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardUpdateAvailableUpdateName,
            ["name": $0]
        ) }
        strings.dashboardUpdateAvailableNoUpdate = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardUpdateAvailableNoUpdate,
            ["name": $0]
        ) }
        strings.dashboardUpdateAvailableDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardUpdateAvailableDescription,
            ["name": $0, "newest_version": $1, "version": $2]
        ) }
        strings.dashboardUpdateAvailableUpdating = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDashboardUpdateAvailableUpdating,
            ["name": $0, "version": $1]
        ) }
        strings.dashboardUpdateAvailableCreateBackupApp = FrontendStrings
            .uiPanelConfigAppsDashboardUpdateAvailableCreateBackupApp
        strings.dashboardUpdateAvailableCreateBackupAppDescription =
            { FrontendStrings.format(
                FrontendStrings.uiPanelConfigAppsDashboardUpdateAvailableCreateBackupAppDescription,
                ["version": $0]
            ) }
        strings.dashboardUpdateAvailableCreateBackupGeneric = FrontendStrings
            .uiPanelConfigAppsDashboardUpdateAvailableCreateBackupGeneric
        strings.configurationNoConfiguration = FrontendStrings.uiPanelConfigAppsConfigurationNoConfiguration
        strings.configurationResetDefaults = FrontendStrings.uiPanelConfigAppsConfigurationResetDefaults
        strings.configurationOptionsHeader = FrontendStrings.uiPanelConfigAppsConfigurationOptionsHeader
        strings.configurationOptionsEditInUi = FrontendStrings.uiPanelConfigAppsConfigurationOptionsEditInUi
        strings.configurationOptionsEditInYaml = FrontendStrings.uiPanelConfigAppsConfigurationOptionsEditInYaml
        strings.configurationOptionsInvalidYaml = FrontendStrings.uiPanelConfigAppsConfigurationOptionsInvalidYaml
        strings.configurationOptionsShowUnusedOptional = FrontendStrings
            .uiPanelConfigAppsConfigurationOptionsShowUnusedOptional
        strings.configurationNetworkHeader = FrontendStrings.uiPanelConfigAppsConfigurationNetworkHeader
        strings.configurationNetworkIntroduction = FrontendStrings.uiPanelConfigAppsConfigurationNetworkIntroduction
        strings.configurationNetworkShowDisabled = FrontendStrings.uiPanelConfigAppsConfigurationNetworkShowDisabled
        strings.configurationNetworkResetDefaults = FrontendStrings.uiPanelConfigAppsConfigurationNetworkResetDefaults
        strings.configurationAudioHeader = FrontendStrings.uiPanelConfigAppsConfigurationAudioHeader
        strings.configurationAudioInput = FrontendStrings.uiPanelConfigAppsConfigurationAudioInput
        strings.configurationAudioOutput = FrontendStrings.uiPanelConfigAppsConfigurationAudioOutput
        strings.configurationAudioDefault = FrontendStrings.uiPanelConfigAppsConfigurationAudioDefault
        strings.configurationAudioFailedToLoadHardware = FrontendStrings
            .uiPanelConfigAppsConfigurationAudioFailedToLoadHardware
        strings.configurationAudioFailedToSave = FrontendStrings.uiPanelConfigAppsConfigurationAudioFailedToSave
        strings.configurationConfirmResetOptionsTitle = FrontendStrings
            .uiPanelConfigAppsConfigurationConfirmResetOptionsTitle
        strings.configurationConfirmResetOptionsText = FrontendStrings
            .uiPanelConfigAppsConfigurationConfirmResetOptionsText
        strings.documentationGetDocumentation = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAppsDocumentationGetDocumentation,
            ["error": $0]
        ) }
        return strings
    }
}
