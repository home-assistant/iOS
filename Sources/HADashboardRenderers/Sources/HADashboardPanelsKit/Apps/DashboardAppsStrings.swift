import Foundation

/// The words of the Apps pages, in English unless the host hands translations in through
/// ``SwiftUICore/EnvironmentValues/dashboardAppsStrings``. A value with arguments is a function of
/// them, in the order they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key under `ui.panel.config.apps`. Written by `apps-gen/kitstrings.py`.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word.
public final class DashboardAppsStrings {
    public init() {}

    // MARK: Words of other parts of the frontend

    /// `ui.panel.config.dashboard.apps.secondary`
    public var settingsDescription = "Run extra applications next to Home Assistant"
    /// `ui.common.update`
    public var update = "Update"
    /// `ui.common.menu`
    public var menu = "Menu"
    /// `ui.common.save`
    public var save = "Save"
    /// `ui.common.reset`
    public var reset = "Reset"
    /// `ui.panel.config.logs.supervisor_logs`
    public var supervisorLogs = "Supervisor logs"
    /// `ui.panel.config.common.learn_more`
    public var learnMore = "Learn more"
    /// What a page says when what it reads could not be read and the server gave no reason.
    public var failedToLoad = "Failed to load"

    // MARK: `ui.panel.config.apps`

    /// `ui.panel.config.apps.caption`
    public var caption = "Apps"
    /// `ui.panel.config.apps.description`
    public var description = "Install and manage apps"
    /// `ui.panel.config.apps.error_loading`
    public var errorLoading = "Error loading apps"

    // MARK: `ui.panel.config.apps.info`

    /// `ui.panel.config.apps.info.what_is_an_app`
    public var infoWhatIsAnApp = "What is an app?"
    /// `ui.panel.config.apps.info.what_is_an_app_description`
    public var infoWhatIsAnAppDescription =
        "Apps run alongside Home Assistant and provide extra features like network monitoring, code editors, "
            + "database management, and more."
    /// `ui.panel.config.apps.info.why_not_available`
    public var infoWhyNotAvailable = "Why you see this page instead of an app store"
    /// `ui.panel.config.apps.info.installation_hint`
    public var infoInstallationHint =
        "Apps require the Home Assistant Operating System. Learn more about installation methods in the documentation."
    /// `ui.panel.config.apps.info.learn_more`
    public var infoLearnMore = "Learn more"
    /// `ui.panel.config.apps.info.dismiss`
    public var infoDismiss = "Don't show again"

    // MARK: `ui.panel.config.apps.state`

    /// `ui.panel.config.apps.state.update_available`
    public var stateUpdateAvailable = "Update available"
    /// `ui.panel.config.apps.state.updating`
    public var stateUpdating = "Updating..."
    /// `ui.panel.config.apps.state.installing`
    public var stateInstalling = "Installing..."
    /// `ui.panel.config.apps.state.uninstalling`
    public var stateUninstalling = "Uninstalling..."
    /// `ui.panel.config.apps.state.installed`
    public var stateInstalled = "Installed"
    /// `ui.panel.config.apps.state.not_installed`
    public var stateNotInstalled = "Not installed"
    /// `ui.panel.config.apps.state.not_available`
    public var stateNotAvailable = "Not available"

    // MARK: `ui.panel.config.apps.installed`

    /// `ui.panel.config.apps.installed.search`
    public var installedSearch: (Int) -> String = { number in
        "Search \(number) \(number == 1 ? "app" : "apps")"
    }

    /// `ui.panel.config.apps.installed.empty_header`
    public var installedEmptyHeader = "Install your first app"
    /// `ui.panel.config.apps.installed.empty_text`
    public var installedEmptyText =
        "Apps run extra software alongside Home Assistant, like a file editor, an MQTT broker, or a media server. "
            + "Find the ones that fit your home in the app store."
    /// `ui.panel.config.apps.installed.no_results`
    public var installedNoResults = "No apps match your search"
    /// `ui.panel.config.apps.installed.add_app`
    public var installedAddApp = "Install app"
    /// `ui.panel.config.apps.installed.app_stopped`
    public var installedAppStopped = "App is stopped"
    /// `ui.panel.config.apps.installed.app_update_available`
    public var installedAppUpdateAvailable = "Update available"
    /// `ui.panel.config.apps.installed.app_running`
    public var installedAppRunning = "App is running"

    // MARK: `ui.panel.config.apps.store`

    /// `ui.panel.config.apps.store.title`
    public var storeTitle = "App store"
    /// `ui.panel.config.apps.store.check_updates`
    public var storeCheckUpdates = "Check for updates"
    /// `ui.panel.config.apps.store.checking_updates`
    public var storeCheckingUpdates = "Checking for app updates..."
    /// `ui.panel.config.apps.store.updates_available`
    public var storeUpdatesAvailable: (Int) -> String = { count in
        "\(count) \(count == 1 ? "app update" : "app updates") available"
    }

    /// `ui.panel.config.apps.store.no_updates`
    public var storeNoUpdates = "No app updates available"
    /// `ui.panel.config.apps.store.repositories`
    public var storeRepositories = "Repositories"
    /// `ui.panel.config.apps.store.registries`
    public var storeRegistries = "Registry credentials"
    /// `ui.panel.config.apps.store.no_results_found`
    public var storeNoResultsFound: (String) -> String = { repository in "No results found in \(repository)" }

    // MARK: `ui.panel.config.apps.repositories`

    /// `ui.panel.config.apps.repositories.maintainer`
    public var repositoriesMaintainer = "Maintainer"
    /// `ui.panel.config.apps.repositories.url`
    public var repositoriesUrl = "URL"
    /// `ui.panel.config.apps.repositories.confirm_remove`
    public var repositoriesConfirmRemove: (String) -> String = { name in "Are you sure you want to remove \(name)?" }
    /// `ui.panel.config.apps.repositories.add_title`
    public var repositoriesAddTitle = "Add repository"
    /// `ui.panel.config.apps.repositories.add`
    public var repositoriesAdd = "Add"
    /// `ui.panel.config.apps.repositories.remove`
    public var repositoriesRemove = "Remove"
    /// `ui.panel.config.apps.repositories.used`
    public var repositoriesUsed = "In use by installed apps"
    /// `ui.panel.config.apps.repositories.no_repositories`
    public var repositoriesNoRepositories = "You don't have any app repositories configured"

    // MARK: `ui.panel.config.apps.registries`

    /// `ui.panel.config.apps.registries.add_title`
    public var registriesAddTitle = "Add registry"
    /// `ui.panel.config.apps.registries.add`
    public var registriesAdd = "Add"
    /// `ui.panel.config.apps.registries.username`
    public var registriesUsername = "Username"
    /// `ui.panel.config.apps.registries.remove`
    public var registriesRemove = "Remove"
    /// `ui.panel.config.apps.registries.confirm_remove`
    public var registriesConfirmRemove: (String) -> String = { name in "Are you sure you want to remove \(name)?" }
    /// `ui.panel.config.apps.registries.no_registries`
    public var registriesNoRegistries = "You don't have any registries configured"
    /// `ui.panel.config.apps.registries.failed_to_add`
    public var registriesFailedToAdd = "Failed to add registry"
    /// `ui.panel.config.apps.registries.failed_to_remove`
    public var registriesFailedToRemove = "Failed to remove registry"
    /// `ui.panel.config.apps.registries.registry`
    public var registriesRegistry = "Registry"
    /// `ui.panel.config.apps.registries.password`
    public var registriesPassword = "Password"

    // MARK: `ui.panel.config.apps.my`

    /// `ui.panel.config.apps.my.add_repository_title`
    public var myAddRepositoryTitle = "Add app repository?"
    /// `ui.panel.config.apps.my.add_repository_description`
    public var myAddRepositoryDescription: (String) -> String = { repository in
        "This app requires a repository that is currently not known. Do you want to add the repository "
            + "\(repository)?"
    }

    /// `ui.panel.config.apps.my.add_repository_store_description`
    public var myAddRepositoryStoreDescription: (String) -> String = { repository in
        "Do you want to add the app repository \(repository)?"
    }

    /// `ui.panel.config.apps.my.error_repository_not_found`
    public var myErrorRepositoryNotFound = "The repository for this app was not found"

    // MARK: `ui.panel.config.apps.panel`

    /// `ui.panel.config.apps.panel.info`
    public var panelInfo = "Info"
    /// `ui.panel.config.apps.panel.documentation`
    public var panelDocumentation = "Documentation"
    /// `ui.panel.config.apps.panel.configuration`
    public var panelConfiguration = "Configuration"
    /// `ui.panel.config.apps.panel.log`
    public var panelLog = "Log"

    // MARK: `ui.panel.config.apps.dashboard`

    /// `ui.panel.config.apps.dashboard.cpu_usage`
    public var dashboardCpuUsage = "CPU usage"
    /// `ui.panel.config.apps.dashboard.ram_usage`
    public var dashboardRamUsage = "RAM usage"
    /// `ui.panel.config.apps.dashboard.controls`
    public var dashboardControls = "Controls"
    /// `ui.panel.config.apps.dashboard.app_running`
    public var dashboardAppRunning = "App is running"
    /// `ui.panel.config.apps.dashboard.app_stopped`
    public var dashboardAppStopped = "App is stopped"
    /// `ui.panel.config.apps.dashboard.current_version`
    public var dashboardCurrentVersion: (String) -> String = { version in "Current version: \(version)" }
    /// `ui.panel.config.apps.dashboard.changelog`
    public var dashboardChangelog = "Changelog"
    /// `ui.panel.config.apps.dashboard.hostname`
    public var dashboardHostname = "Hostname"
    /// `ui.panel.config.apps.dashboard.visit_app_page`
    public var dashboardVisitAppPage: (String) -> String = { name in "Visit \(name) page for more details." }
    /// `ui.panel.config.apps.dashboard.start`
    public var dashboardStart = "Start"
    /// `ui.panel.config.apps.dashboard.stop`
    public var dashboardStop = "Stop"
    /// `ui.panel.config.apps.dashboard.restart`
    public var dashboardRestart = "Restart"
    /// `ui.panel.config.apps.dashboard.rebuild`
    public var dashboardRebuild = "Rebuild"
    /// `ui.panel.config.apps.dashboard.uninstall`
    public var dashboardUninstall = "Uninstall"
    /// `ui.panel.config.apps.dashboard.install`
    public var dashboardInstall = "Install"
    /// `ui.panel.config.apps.dashboard.open_web_ui`
    public var dashboardOpenWebUi = "Open Web UI"
    /// `ui.panel.config.apps.dashboard.failed_to_save`
    public var dashboardFailedToSave: (String) -> String = { error in "Failed to save: \(error)" }
    /// `ui.panel.config.apps.dashboard.failed_to_reset`
    public var dashboardFailedToReset: (String) -> String = { error in "Failed to reset: \(error)" }
    /// `ui.panel.config.apps.dashboard.failed_to_restart`
    public var dashboardFailedToRestart: (String) -> String = { name in "Failed to restart \(name)" }
    /// `ui.panel.config.apps.dashboard.uninstalling`
    public var dashboardUninstalling = "Uninstalling..."
    /// `ui.panel.config.apps.dashboard.protection_mode.title`
    public var dashboardProtectionModeTitle = "Protection mode disabled!"
    /// `ui.panel.config.apps.dashboard.protection_mode.content`
    public var dashboardProtectionModeContent =
        "Protection mode on this app is disabled! This gives the app full access to the entire system, which is "
            + "more risky for your system if the app is compromised. Only disable protection mode if you know what you "
            + "are doing."
    /// `ui.panel.config.apps.dashboard.protection_mode.enable`
    public var dashboardProtectionModeEnable = "Enable"
    /// `ui.panel.config.apps.dashboard.system_managed.title`
    public var dashboardSystemManagedTitle = "System managed"
    /// `ui.panel.config.apps.dashboard.system_managed.description`
    public var dashboardSystemManagedDescription =
        "This app is managed by the system. Settings are automatically configured and changes may be overwritten."
    /// `ui.panel.config.apps.dashboard.system_managed.take_control`
    public var dashboardSystemManagedTakeControl = "Take control"
    /// `ui.panel.config.apps.dashboard.system_managed.badge`
    public var dashboardSystemManagedBadge = "System managed"
    /// `ui.panel.config.apps.dashboard.option.boot.title`
    public var dashboardOptionBootTitle = "Start on boot"
    /// `ui.panel.config.apps.dashboard.option.boot.description`
    public var dashboardOptionBootDescription = "Automatically start this app when Home Assistant starts."
    /// `ui.panel.config.apps.dashboard.option.watchdog.title`
    public var dashboardOptionWatchdogTitle = "Watchdog"
    /// `ui.panel.config.apps.dashboard.option.watchdog.description`
    public var dashboardOptionWatchdogDescription = "Automatically restart this app when it crashes."
    /// `ui.panel.config.apps.dashboard.option.auto_update.title`
    public var dashboardOptionAutoUpdateTitle = "Auto update"
    /// `ui.panel.config.apps.dashboard.option.auto_update.description`
    public var dashboardOptionAutoUpdateDescription = "Automatically update this app when a new version is available."
    /// `ui.panel.config.apps.dashboard.option.ingress_panel.title`
    public var dashboardOptionIngressPanelTitle = "Show in sidebar"
    /// `ui.panel.config.apps.dashboard.option.ingress_panel.description`
    public var dashboardOptionIngressPanelDescription = "Show a shortcut to this app in the sidebar."
    /// `ui.panel.config.apps.dashboard.option.protected.title`
    public var dashboardOptionProtectedTitle = "Protection mode"
    /// `ui.panel.config.apps.dashboard.option.protected.description`
    public var dashboardOptionProtectedDescription = "Prevent the app from getting full access to the system."
    /// `ui.panel.config.apps.dashboard.capability.stages.experimental`
    public var dashboardCapabilityStagesExperimental = "Experimental"
    /// `ui.panel.config.apps.dashboard.capability.stages.deprecated`
    public var dashboardCapabilityStagesDeprecated = "Deprecated"
    /// `ui.panel.config.apps.dashboard.capability.state.started`
    public var dashboardCapabilityStateStarted = "Running"
    /// `ui.panel.config.apps.dashboard.capability.state.stopped`
    public var dashboardCapabilityStateStopped = "Stopped"
    /// `ui.panel.config.apps.dashboard.capability.state.error`
    public var dashboardCapabilityStateError = "Error"
    /// `ui.panel.config.apps.dashboard.capability.state.startup`
    public var dashboardCapabilityStateStartup = "Starting"
    /// `ui.panel.config.apps.dashboard.capability.state.unknown`
    public var dashboardCapabilityStateUnknown = "Unknown"
    /// `ui.panel.config.apps.dashboard.capability.label.rating`
    public var dashboardCapabilityLabelRating = "Rating"
    /// `ui.panel.config.apps.dashboard.capability.label.host`
    public var dashboardCapabilityLabelHost = "Host"
    /// `ui.panel.config.apps.dashboard.capability.label.hardware`
    public var dashboardCapabilityLabelHardware = "Hardware access"
    /// `ui.panel.config.apps.dashboard.capability.label.core`
    public var dashboardCapabilityLabelCore = "Home Assistant"
    /// `ui.panel.config.apps.dashboard.capability.label.docker`
    public var dashboardCapabilityLabelDocker = "Docker"
    /// `ui.panel.config.apps.dashboard.capability.label.host_pid`
    public var dashboardCapabilityLabelHostPid = "Host PID"
    /// `ui.panel.config.apps.dashboard.capability.label.apparmor`
    public var dashboardCapabilityLabelApparmor = "AppArmor"
    /// `ui.panel.config.apps.dashboard.capability.label.auth`
    public var dashboardCapabilityLabelAuth = "Auth API"
    /// `ui.panel.config.apps.dashboard.capability.label.ingress`
    public var dashboardCapabilityLabelIngress = "Ingress"
    /// `ui.panel.config.apps.dashboard.capability.label.signed`
    public var dashboardCapabilityLabelSigned = "Signed"
    /// `ui.panel.config.apps.dashboard.capability.role.manager`
    public var dashboardCapabilityRoleManager = "manager"
    /// `ui.panel.config.apps.dashboard.capability.role.default`
    public var dashboardCapabilityRoleDefault = "default"
    /// `ui.panel.config.apps.dashboard.capability.role.homeassistant`
    public var dashboardCapabilityRoleHomeassistant = "homeassistant"
    /// `ui.panel.config.apps.dashboard.capability.role.backup`
    public var dashboardCapabilityRoleBackup = "backup"
    /// `ui.panel.config.apps.dashboard.capability.role.admin`
    public var dashboardCapabilityRoleAdmin = "admin"
    /// `ui.panel.config.apps.dashboard.capability.stage.title`
    public var dashboardCapabilityStageTitle = "App stage"
    /// `ui.panel.config.apps.dashboard.capability.stage.description`
    public var dashboardCapabilityStageDescription = "This app has a specific stage classification."
    /// `ui.panel.config.apps.dashboard.capability.rating.title`
    public var dashboardCapabilityRatingTitle = "Security rating"
    /// `ui.panel.config.apps.dashboard.capability.rating.description`
    public var dashboardCapabilityRatingDescription: (String) -> String = { max in
        "This shows the security rating of the app on a scale from 1 to \(max). Higher is better."
    }

    /// `ui.panel.config.apps.dashboard.capability.host_network.title`
    public var dashboardCapabilityHostNetworkTitle = "Host network"
    /// `ui.panel.config.apps.dashboard.capability.host_network.description`
    public var dashboardCapabilityHostNetworkDescription = "This app uses the host network stack."
    /// `ui.panel.config.apps.dashboard.capability.full_access.title`
    public var dashboardCapabilityFullAccessTitle = "Full hardware access"
    /// `ui.panel.config.apps.dashboard.capability.full_access.description`
    public var dashboardCapabilityFullAccessDescription = "This app has full access to the hardware."
    /// `ui.panel.config.apps.dashboard.capability.homeassistant_api.title`
    public var dashboardCapabilityHomeassistantApiTitle = "Home Assistant API"
    /// `ui.panel.config.apps.dashboard.capability.homeassistant_api.description`
    public var dashboardCapabilityHomeassistantApiDescription = "This app has access to the Home Assistant API."
    /// `ui.panel.config.apps.dashboard.capability.hassio_api.title`
    public var dashboardCapabilityHassioApiTitle = "Supervisor API"
    /// `ui.panel.config.apps.dashboard.capability.hassio_api.description`
    public var dashboardCapabilityHassioApiDescription = "This app has access to the Supervisor API."
    /// `ui.panel.config.apps.dashboard.capability.docker_api.title`
    public var dashboardCapabilityDockerApiTitle = "Docker API"
    /// `ui.panel.config.apps.dashboard.capability.docker_api.description`
    public var dashboardCapabilityDockerApiDescription = "This app has access to the Docker API."
    /// `ui.panel.config.apps.dashboard.capability.host_pid.title`
    public var dashboardCapabilityHostPidTitle = "Host PID namespace"
    /// `ui.panel.config.apps.dashboard.capability.host_pid.description`
    public var dashboardCapabilityHostPidDescription = "This app has access to the host PID namespace."
    /// `ui.panel.config.apps.dashboard.capability.apparmor.title`
    public var dashboardCapabilityApparmorTitle = "AppArmor"
    /// `ui.panel.config.apps.dashboard.capability.apparmor.description`
    public var dashboardCapabilityApparmorDescription = "This shows the AppArmor status of the app."
    /// `ui.panel.config.apps.dashboard.capability.auth_api.title`
    public var dashboardCapabilityAuthApiTitle = "Auth API"
    /// `ui.panel.config.apps.dashboard.capability.auth_api.description`
    public var dashboardCapabilityAuthApiDescription = "This app has access to the Auth API."
    /// `ui.panel.config.apps.dashboard.capability.ingress.title`
    public var dashboardCapabilityIngressTitle = "Ingress"
    /// `ui.panel.config.apps.dashboard.capability.ingress.description`
    public var dashboardCapabilityIngressDescription = "This app supports ingress for secure access."
    /// `ui.panel.config.apps.dashboard.capability.signed.title`
    public var dashboardCapabilitySignedTitle = "Signed"
    /// `ui.panel.config.apps.dashboard.capability.signed.description`
    public var dashboardCapabilitySignedDescription = "This app is cryptographically signed."
    /// `ui.panel.config.apps.dashboard.action_error.install`
    public var dashboardActionErrorInstall = "Failed to install app"
    /// `ui.panel.config.apps.dashboard.action_error.start`
    public var dashboardActionErrorStart = "Failed to start app"
    /// `ui.panel.config.apps.dashboard.action_error.stop`
    public var dashboardActionErrorStop = "Failed to stop app"
    /// `ui.panel.config.apps.dashboard.action_error.restart`
    public var dashboardActionErrorRestart = "Failed to restart app"
    /// `ui.panel.config.apps.dashboard.action_error.rebuild`
    public var dashboardActionErrorRebuild = "Failed to rebuild app"
    /// `ui.panel.config.apps.dashboard.action_error.uninstall`
    public var dashboardActionErrorUninstall = "Failed to uninstall app"
    /// `ui.panel.config.apps.dashboard.action_error.get_changelog`
    public var dashboardActionErrorGetChangelog = "Failed to get changelog"
    /// `ui.panel.config.apps.dashboard.action_error.start_invalid_config`
    public var dashboardActionErrorStartInvalidConfig = "Invalid configuration"
    /// `ui.panel.config.apps.dashboard.action_error.go_to_config`
    public var dashboardActionErrorGoToConfig = "Go to configuration"
    /// `ui.panel.config.apps.dashboard.action_error.validate_config`
    public var dashboardActionErrorValidateConfig = "Failed to validate app configuration"
    /// `ui.panel.config.apps.dashboard.action_error.view_supervisor_logs`
    public var dashboardActionErrorViewSupervisorLogs = "View supervisor logs"
    /// `ui.panel.config.apps.dashboard.uninstall_dialog.title`
    public var dashboardUninstallDialogTitle = "Uninstall app"
    /// `ui.panel.config.apps.dashboard.uninstall_dialog.text`
    public var dashboardUninstallDialogText: (String) -> String = { name in
        "\(name) and everything in its private data folder will be permanently deleted, including any databases, "
            + "credentials, and other internal state it kept there."
    }

    /// `ui.panel.config.apps.dashboard.uninstall_dialog.remove_config`
    public var dashboardUninstallDialogRemoveConfig = "Also delete the app's configuration folder (if used)"
    /// `ui.panel.config.apps.dashboard.uninstall_dialog.uninstall`
    public var dashboardUninstallDialogUninstall = "Uninstall"
    /// `ui.panel.config.apps.dashboard.restart_dialog.title`
    public var dashboardRestartDialogTitle: (String) -> String = { name in "Restart \(name)?" }
    /// `ui.panel.config.apps.dashboard.restart_dialog.text`
    public var dashboardRestartDialogText = "The app needs to be restarted for the changes to take effect."
    /// `ui.panel.config.apps.dashboard.restart_dialog.restart`
    public var dashboardRestartDialogRestart = "Restart"
    /// `ui.panel.config.apps.dashboard.update_available.update_name`
    public var dashboardUpdateAvailableUpdateName: (String) -> String = { name in "Update \(name)" }
    /// `ui.panel.config.apps.dashboard.update_available.no_update`
    public var dashboardUpdateAvailableNoUpdate: (String) -> String = { name in "\(name) is up to date." }
    /// `ui.panel.config.apps.dashboard.update_available.description`
    public var dashboardUpdateAvailableDescription: (String, String, String) -> String = {
        name, newestVersion, version in
        "\(name) \(newestVersion) is available. You are running \(version)."
    }

    /// `ui.panel.config.apps.dashboard.update_available.updating`
    public var dashboardUpdateAvailableUpdating: (String, String) -> String = { name, version in
        "Updating \(name) to \(version)..."
    }

    /// `ui.panel.config.apps.dashboard.update_available.create_backup.app`
    public var dashboardUpdateAvailableCreateBackupApp = "Create backup before updating"
    /// `ui.panel.config.apps.dashboard.update_available.create_backup.app_description`
    public var dashboardUpdateAvailableCreateBackupAppDescription: (String) -> String = { version in
        "Creates a backup of \(version) before updating."
    }

    /// `ui.panel.config.apps.dashboard.update_available.create_backup.generic`
    public var dashboardUpdateAvailableCreateBackupGeneric = "Create backup"

    // MARK: `ui.panel.config.apps.configuration`

    /// `ui.panel.config.apps.configuration.no_configuration`
    public var configurationNoConfiguration = "This app has no configuration options."
    /// `ui.panel.config.apps.configuration.reset_defaults`
    public var configurationResetDefaults = "Reset to defaults"
    /// `ui.panel.config.apps.configuration.options.header`
    public var configurationOptionsHeader = "Options"
    /// `ui.panel.config.apps.configuration.options.edit_in_ui`
    public var configurationOptionsEditInUi = "Edit in UI"
    /// `ui.panel.config.apps.configuration.options.edit_in_yaml`
    public var configurationOptionsEditInYaml = "Edit in YAML"
    /// `ui.panel.config.apps.configuration.options.invalid_yaml`
    public var configurationOptionsInvalidYaml = "Invalid YAML"
    /// `ui.panel.config.apps.configuration.options.show_unused_optional`
    public var configurationOptionsShowUnusedOptional = "Show unused optional configuration options"
    /// `ui.panel.config.apps.configuration.network.header`
    public var configurationNetworkHeader = "Network"
    /// `ui.panel.config.apps.configuration.network.introduction`
    public var configurationNetworkIntroduction = "Configure the network ports that this app uses."
    /// `ui.panel.config.apps.configuration.network.show_disabled`
    public var configurationNetworkShowDisabled = "Show disabled ports"
    /// `ui.panel.config.apps.configuration.network.reset_defaults`
    public var configurationNetworkResetDefaults = "Reset to defaults"
    /// `ui.panel.config.apps.configuration.audio.header`
    public var configurationAudioHeader = "Audio"
    /// `ui.panel.config.apps.configuration.audio.input`
    public var configurationAudioInput = "Audio input"
    /// `ui.panel.config.apps.configuration.audio.output`
    public var configurationAudioOutput = "Audio output"
    /// `ui.panel.config.apps.configuration.audio.default`
    public var configurationAudioDefault = "Default"
    /// `ui.panel.config.apps.configuration.audio.failed_to_load_hardware`
    public var configurationAudioFailedToLoadHardware = "Failed to fetch audio hardware"
    /// `ui.panel.config.apps.configuration.audio.failed_to_save`
    public var configurationAudioFailedToSave = "Failed to set audio device"
    /// `ui.panel.config.apps.configuration.confirm.reset_options.title`
    public var configurationConfirmResetOptionsTitle = "Reset options?"
    /// `ui.panel.config.apps.configuration.confirm.reset_options.text`
    public var configurationConfirmResetOptionsText =
        "Are you sure you want to reset all options to their default values?"

    // MARK: `ui.panel.config.apps.documentation`

    /// `ui.panel.config.apps.documentation.get_documentation`
    public var documentationGetDocumentation: (String) -> String = { error in "Failed to get documentation: \(error)" }
}
