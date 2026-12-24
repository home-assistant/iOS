import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Apps pages' words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`apps-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardAppsStringsAppTests {
    private static let app = DashboardAppsStrings.app
    private static let kit = DashboardAppsStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardAppsStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardAppsStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardAppsStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardAppsStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.settingsDescription, "settingsDescription")
        same(\.update, "update")
        same(\.menu, "menu")
        same(\.save, "save")
        same(\.reset, "reset")
        same(\.supervisorLogs, "supervisorLogs")
        same(\.learnMore, "learnMore")
        same(\.failedToLoad, "failedToLoad")
        same(\.caption, "caption")
        same(\.description, "description")
        same(\.errorLoading, "errorLoading")
        same(\.infoWhatIsAnApp, "infoWhatIsAnApp")
        same(\.infoWhatIsAnAppDescription, "infoWhatIsAnAppDescription")
        same(\.infoWhyNotAvailable, "infoWhyNotAvailable")
        same(\.infoInstallationHint, "infoInstallationHint")
        same(\.infoLearnMore, "infoLearnMore")
        same(\.infoDismiss, "infoDismiss")
        same(\.stateUpdateAvailable, "stateUpdateAvailable")
        same(\.stateUpdating, "stateUpdating")
        same(\.stateInstalling, "stateInstalling")
        same(\.stateUninstalling, "stateUninstalling")
        same(\.stateInstalled, "stateInstalled")
        same(\.stateNotInstalled, "stateNotInstalled")
        same(\.stateNotAvailable, "stateNotAvailable")
        same(\.installedSearch, 0, "installedSearch")
        same(\.installedSearch, 1, "installedSearch")
        same(\.installedSearch, 2, "installedSearch")
        same(\.installedSearch, 7, "installedSearch")
        same(\.installedEmptyHeader, "installedEmptyHeader")
        same(\.installedEmptyText, "installedEmptyText")
        same(\.installedNoResults, "installedNoResults")
        same(\.installedAddApp, "installedAddApp")
        same(\.installedAppStopped, "installedAppStopped")
        same(\.installedAppUpdateAvailable, "installedAppUpdateAvailable")
        same(\.installedAppRunning, "installedAppRunning")
        same(\.storeTitle, "storeTitle")
        same(\.storeCheckUpdates, "storeCheckUpdates")
        same(\.storeCheckingUpdates, "storeCheckingUpdates")
        same(\.storeUpdatesAvailable, 0, "storeUpdatesAvailable")
        same(\.storeUpdatesAvailable, 1, "storeUpdatesAvailable")
        same(\.storeUpdatesAvailable, 2, "storeUpdatesAvailable")
        same(\.storeUpdatesAvailable, 7, "storeUpdatesAvailable")
        same(\.storeNoUpdates, "storeNoUpdates")
        same(\.storeRepositories, "storeRepositories")
        same(\.storeRegistries, "storeRegistries")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.storeNoResultsFound, "Alpha", "storeNoResultsFound")
        same(\.repositoriesMaintainer, "repositoriesMaintainer")
        same(\.repositoriesUrl, "repositoriesUrl")
        same(\.repositoriesConfirmRemove, "Alpha", "repositoriesConfirmRemove")
        same(\.repositoriesAddTitle, "repositoriesAddTitle")
        same(\.repositoriesAdd, "repositoriesAdd")
        same(\.repositoriesRemove, "repositoriesRemove")
        same(\.repositoriesUsed, "repositoriesUsed")
        same(\.repositoriesNoRepositories, "repositoriesNoRepositories")
        same(\.registriesAddTitle, "registriesAddTitle")
        same(\.registriesAdd, "registriesAdd")
        same(\.registriesUsername, "registriesUsername")
        same(\.registriesRemove, "registriesRemove")
        same(\.registriesConfirmRemove, "Alpha", "registriesConfirmRemove")
        same(\.registriesNoRegistries, "registriesNoRegistries")
        same(\.registriesFailedToAdd, "registriesFailedToAdd")
        same(\.registriesFailedToRemove, "registriesFailedToRemove")
        same(\.registriesRegistry, "registriesRegistry")
        same(\.registriesPassword, "registriesPassword")
        same(\.myAddRepositoryTitle, "myAddRepositoryTitle")
        same(\.myAddRepositoryDescription, "Alpha", "myAddRepositoryDescription")
        same(\.myAddRepositoryStoreDescription, "Alpha", "myAddRepositoryStoreDescription")
        same(\.myErrorRepositoryNotFound, "myErrorRepositoryNotFound")
        same(\.panelInfo, "panelInfo")
        same(\.panelDocumentation, "panelDocumentation")
        same(\.panelConfiguration, "panelConfiguration")
        same(\.panelLog, "panelLog")
        same(\.dashboardCpuUsage, "dashboardCpuUsage")
        same(\.dashboardRamUsage, "dashboardRamUsage")
        same(\.dashboardControls, "dashboardControls")
        same(\.dashboardAppRunning, "dashboardAppRunning")
        same(\.dashboardAppStopped, "dashboardAppStopped")
        same(\.dashboardCurrentVersion, "Alpha", "dashboardCurrentVersion")
        same(\.dashboardChangelog, "dashboardChangelog")
        same(\.dashboardHostname, "dashboardHostname")
        same(\.dashboardVisitAppPage, "Alpha", "dashboardVisitAppPage")
        same(\.dashboardStart, "dashboardStart")
        same(\.dashboardStop, "dashboardStop")
        same(\.dashboardRestart, "dashboardRestart")
        same(\.dashboardRebuild, "dashboardRebuild")
        same(\.dashboardUninstall, "dashboardUninstall")
        same(\.dashboardInstall, "dashboardInstall")
        same(\.dashboardOpenWebUi, "dashboardOpenWebUi")
        same(\.dashboardFailedToSave, "Alpha", "dashboardFailedToSave")
        same(\.dashboardFailedToReset, "Alpha", "dashboardFailedToReset")
    }

    @Test func theWordsAreTheKitsInEnglish3() {
        same(\.dashboardFailedToRestart, "Alpha", "dashboardFailedToRestart")
        same(\.dashboardUninstalling, "dashboardUninstalling")
        same(\.dashboardProtectionModeTitle, "dashboardProtectionModeTitle")
        same(\.dashboardProtectionModeContent, "dashboardProtectionModeContent")
        same(\.dashboardProtectionModeEnable, "dashboardProtectionModeEnable")
        same(\.dashboardSystemManagedTitle, "dashboardSystemManagedTitle")
        same(\.dashboardSystemManagedDescription, "dashboardSystemManagedDescription")
        same(\.dashboardSystemManagedTakeControl, "dashboardSystemManagedTakeControl")
        same(\.dashboardSystemManagedBadge, "dashboardSystemManagedBadge")
        same(\.dashboardOptionBootTitle, "dashboardOptionBootTitle")
        same(\.dashboardOptionBootDescription, "dashboardOptionBootDescription")
        same(\.dashboardOptionWatchdogTitle, "dashboardOptionWatchdogTitle")
        same(\.dashboardOptionWatchdogDescription, "dashboardOptionWatchdogDescription")
        same(\.dashboardOptionAutoUpdateTitle, "dashboardOptionAutoUpdateTitle")
        same(\.dashboardOptionAutoUpdateDescription, "dashboardOptionAutoUpdateDescription")
        same(\.dashboardOptionIngressPanelTitle, "dashboardOptionIngressPanelTitle")
        same(\.dashboardOptionIngressPanelDescription, "dashboardOptionIngressPanelDescription")
        same(\.dashboardOptionProtectedTitle, "dashboardOptionProtectedTitle")
        same(\.dashboardOptionProtectedDescription, "dashboardOptionProtectedDescription")
        same(\.dashboardCapabilityStagesExperimental, "dashboardCapabilityStagesExperimental")
        same(\.dashboardCapabilityStagesDeprecated, "dashboardCapabilityStagesDeprecated")
        same(\.dashboardCapabilityStateStarted, "dashboardCapabilityStateStarted")
        same(\.dashboardCapabilityStateStopped, "dashboardCapabilityStateStopped")
        same(\.dashboardCapabilityStateError, "dashboardCapabilityStateError")
        same(\.dashboardCapabilityStateStartup, "dashboardCapabilityStateStartup")
        same(\.dashboardCapabilityStateUnknown, "dashboardCapabilityStateUnknown")
        same(\.dashboardCapabilityLabelRating, "dashboardCapabilityLabelRating")
        same(\.dashboardCapabilityLabelHost, "dashboardCapabilityLabelHost")
        same(\.dashboardCapabilityLabelHardware, "dashboardCapabilityLabelHardware")
        same(\.dashboardCapabilityLabelCore, "dashboardCapabilityLabelCore")
        same(\.dashboardCapabilityLabelDocker, "dashboardCapabilityLabelDocker")
        same(\.dashboardCapabilityLabelHostPid, "dashboardCapabilityLabelHostPid")
        same(\.dashboardCapabilityLabelApparmor, "dashboardCapabilityLabelApparmor")
        same(\.dashboardCapabilityLabelAuth, "dashboardCapabilityLabelAuth")
        same(\.dashboardCapabilityLabelIngress, "dashboardCapabilityLabelIngress")
        same(\.dashboardCapabilityLabelSigned, "dashboardCapabilityLabelSigned")
        same(\.dashboardCapabilityRoleManager, "dashboardCapabilityRoleManager")
        same(\.dashboardCapabilityRoleDefault, "dashboardCapabilityRoleDefault")
        same(\.dashboardCapabilityRoleHomeassistant, "dashboardCapabilityRoleHomeassistant")
        same(\.dashboardCapabilityRoleBackup, "dashboardCapabilityRoleBackup")
        same(\.dashboardCapabilityRoleAdmin, "dashboardCapabilityRoleAdmin")
        same(\.dashboardCapabilityStageTitle, "dashboardCapabilityStageTitle")
        same(\.dashboardCapabilityStageDescription, "dashboardCapabilityStageDescription")
        same(\.dashboardCapabilityRatingTitle, "dashboardCapabilityRatingTitle")
        same(\.dashboardCapabilityRatingDescription, "Alpha", "dashboardCapabilityRatingDescription")
    }

    @Test func theWordsAreTheKitsInEnglish4() {
        same(\.dashboardCapabilityHostNetworkTitle, "dashboardCapabilityHostNetworkTitle")
        same(\.dashboardCapabilityHostNetworkDescription, "dashboardCapabilityHostNetworkDescription")
        same(\.dashboardCapabilityFullAccessTitle, "dashboardCapabilityFullAccessTitle")
        same(\.dashboardCapabilityFullAccessDescription, "dashboardCapabilityFullAccessDescription")
        same(\.dashboardCapabilityHomeassistantApiTitle, "dashboardCapabilityHomeassistantApiTitle")
        same(\.dashboardCapabilityHomeassistantApiDescription, "dashboardCapabilityHomeassistantApiDescription")
        same(\.dashboardCapabilityHassioApiTitle, "dashboardCapabilityHassioApiTitle")
        same(\.dashboardCapabilityHassioApiDescription, "dashboardCapabilityHassioApiDescription")
        same(\.dashboardCapabilityDockerApiTitle, "dashboardCapabilityDockerApiTitle")
        same(\.dashboardCapabilityDockerApiDescription, "dashboardCapabilityDockerApiDescription")
        same(\.dashboardCapabilityHostPidTitle, "dashboardCapabilityHostPidTitle")
        same(\.dashboardCapabilityHostPidDescription, "dashboardCapabilityHostPidDescription")
        same(\.dashboardCapabilityApparmorTitle, "dashboardCapabilityApparmorTitle")
        same(\.dashboardCapabilityApparmorDescription, "dashboardCapabilityApparmorDescription")
        same(\.dashboardCapabilityAuthApiTitle, "dashboardCapabilityAuthApiTitle")
        same(\.dashboardCapabilityAuthApiDescription, "dashboardCapabilityAuthApiDescription")
        same(\.dashboardCapabilityIngressTitle, "dashboardCapabilityIngressTitle")
        same(\.dashboardCapabilityIngressDescription, "dashboardCapabilityIngressDescription")
        same(\.dashboardCapabilitySignedTitle, "dashboardCapabilitySignedTitle")
        same(\.dashboardCapabilitySignedDescription, "dashboardCapabilitySignedDescription")
        same(\.dashboardActionErrorInstall, "dashboardActionErrorInstall")
        same(\.dashboardActionErrorStart, "dashboardActionErrorStart")
        same(\.dashboardActionErrorStop, "dashboardActionErrorStop")
        same(\.dashboardActionErrorRestart, "dashboardActionErrorRestart")
        same(\.dashboardActionErrorRebuild, "dashboardActionErrorRebuild")
        same(\.dashboardActionErrorUninstall, "dashboardActionErrorUninstall")
        same(\.dashboardActionErrorGetChangelog, "dashboardActionErrorGetChangelog")
        same(\.dashboardActionErrorStartInvalidConfig, "dashboardActionErrorStartInvalidConfig")
        same(\.dashboardActionErrorGoToConfig, "dashboardActionErrorGoToConfig")
        same(\.dashboardActionErrorValidateConfig, "dashboardActionErrorValidateConfig")
        same(\.dashboardActionErrorViewSupervisorLogs, "dashboardActionErrorViewSupervisorLogs")
        same(\.dashboardUninstallDialogTitle, "dashboardUninstallDialogTitle")
        same(\.dashboardUninstallDialogText, "Alpha", "dashboardUninstallDialogText")
        same(\.dashboardUninstallDialogRemoveConfig, "dashboardUninstallDialogRemoveConfig")
        same(\.dashboardUninstallDialogUninstall, "dashboardUninstallDialogUninstall")
        same(\.dashboardRestartDialogTitle, "Alpha", "dashboardRestartDialogTitle")
        same(\.dashboardRestartDialogText, "dashboardRestartDialogText")
        same(\.dashboardRestartDialogRestart, "dashboardRestartDialogRestart")
        same(\.dashboardUpdateAvailableUpdateName, "Alpha", "dashboardUpdateAvailableUpdateName")
        same(\.dashboardUpdateAvailableNoUpdate, "Alpha", "dashboardUpdateAvailableNoUpdate")
        same(\.dashboardUpdateAvailableDescription, ("Alpha", "Beta", "Gamma"), "dashboardUpdateAvailableDescription")
        same(\.dashboardUpdateAvailableUpdating, "Alpha", "Beta", "dashboardUpdateAvailableUpdating")
        same(\.dashboardUpdateAvailableCreateBackupApp, "dashboardUpdateAvailableCreateBackupApp")
        same(
            \.dashboardUpdateAvailableCreateBackupAppDescription,
            "Alpha",
            "dashboardUpdateAvailableCreateBackupAppDescription"
        )
        same(\.dashboardUpdateAvailableCreateBackupGeneric, "dashboardUpdateAvailableCreateBackupGeneric")
    }

    @Test func theWordsAreTheKitsInEnglish5() {
        same(\.configurationNoConfiguration, "configurationNoConfiguration")
        same(\.configurationResetDefaults, "configurationResetDefaults")
        same(\.configurationOptionsHeader, "configurationOptionsHeader")
        same(\.configurationOptionsEditInUi, "configurationOptionsEditInUi")
        same(\.configurationOptionsEditInYaml, "configurationOptionsEditInYaml")
        same(\.configurationOptionsInvalidYaml, "configurationOptionsInvalidYaml")
        same(\.configurationOptionsShowUnusedOptional, "configurationOptionsShowUnusedOptional")
        same(\.configurationNetworkHeader, "configurationNetworkHeader")
        same(\.configurationNetworkIntroduction, "configurationNetworkIntroduction")
        same(\.configurationNetworkShowDisabled, "configurationNetworkShowDisabled")
        same(\.configurationNetworkResetDefaults, "configurationNetworkResetDefaults")
        same(\.configurationAudioHeader, "configurationAudioHeader")
        same(\.configurationAudioInput, "configurationAudioInput")
        same(\.configurationAudioOutput, "configurationAudioOutput")
        same(\.configurationAudioDefault, "configurationAudioDefault")
        same(\.configurationAudioFailedToLoadHardware, "configurationAudioFailedToLoadHardware")
        same(\.configurationAudioFailedToSave, "configurationAudioFailedToSave")
        same(\.configurationConfirmResetOptionsTitle, "configurationConfirmResetOptionsTitle")
        same(\.configurationConfirmResetOptionsText, "configurationConfirmResetOptionsText")
        same(\.documentationGetDocumentation, "Alpha", "documentationGetDocumentation")
    }

    /// The words are held by reference and read once: every page drawn asks for them.
    @Test func theWordsAreReadOnce() {
        let first = DashboardAppsStrings.app
        let second = DashboardAppsStrings.app
        #expect(first === second)
    }
}
