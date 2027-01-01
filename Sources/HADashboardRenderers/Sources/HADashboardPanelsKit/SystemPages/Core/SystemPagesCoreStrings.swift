import Foundation
import HADashboardUIKit

/// The words of the core's settings pages of this folder (logs, the home's information, restart,
/// system information, labs, entity id format, AI), in English: the frontend's
/// (`src/translations/en.json`), key by key. A value with arguments is a function of them.
///
/// What the older system pages already say (`DashboardSystemStrings`) is read from there.
public struct SystemPagesCoreStrings {
    // MARK: Logs (`ui.panel.config.logs.*`)

    /// `ui.panel.config.logs.log_provider`
    public var logsProvider = "Log provider"
    /// `ui.panel.config.logs.show_condensed_logs`
    public var logsShowCondensed = "Show condensed logs"
    /// `ui.panel.config.logs.download_logs`
    public var logsDownload = "Download logs"
    /// `ui.panel.config.logs.select_number_of_lines`
    public var logsSelectNumberOfLines = "Select number of lines to download"
    /// `ui.panel.config.logs.lines`
    public var logsLines = "Lines"
    /// `ui.common.download`
    public var download = "Download"
    /// `ui.panel.config.logs.no_errors`
    public var logsNoErrors = "No errors have been reported"
    /// `ui.panel.config.logs.no_issues_search`: "No issues found for search term ''{term}''"
    public var logsNoIssuesSearch: (_ term: String) -> String = { "No issues found for search term '\($0)'" }
    /// `ui.panel.config.logs.no_issues_integration`: "No issues found for {integration}"
    public var logsNoIssuesIntegration: (_ integration: String) -> String = { "No issues found for \($0)" }
    /// `ui.panel.config.logs.no_issues_filters`
    public var logsNoIssuesFilters = "No issues match the selected filters"
    /// `ui.panel.config.logs.failed_get_logs`: "Failed to get {provider} logs, {error}"
    public var logsFailedGetLogs: (_ provider: String, _ error: String) -> String = {
        "Failed to get \($0) logs, \($1)"
    }

    /// `ui.panel.config.logs.log_file_disabled.environment`
    public var logsFileDisabledEnvironment = "Home Assistant is not writing a log file because "
        + "HA_DISABLE_LOG_FILE is set. Raw log view and log download are unavailable."
    /// `ui.panel.config.logs.provider_not_found`
    public var logsProviderNotFound = "Log provider not found"
    /// `ui.panel.config.logs.provider_not_available`: "Logs for ''{provider}'' are not available
    /// on your system."
    public var logsProviderNotAvailable: (_ provider: String) -> String = {
        "Logs for '\($0)' are not available on your system."
    }

    /// `ui.panel.config.integrations.config_entry.live_log.waiting`: what the raw log of the picked
    /// integrations says until a line comes.
    public var logsIntegrationWaiting: (_ integration: String) -> String = {
        "Waiting for log messages from \($0)…"
    }

    /// `ui.panel.config.integrations.config_entry.live_log.unsupported`
    public var logsIntegrationUnsupported = "This version of Home Assistant can't stream the log."

    /// `ui.panel.config.logs.live`
    public var logsLive = "Live"
    /// `ui.components.subpage-data-table.filters`
    public var filters = "Filters"
    /// `ui.components.subpage-data-table.clear_filter`
    public var clearFilters = "Clear filter"

    // MARK: Home information (`ui.panel.config.core.section.core.*`)

    /// `ui.common.edit`: what leads to the home zone's editor, under "Location".
    public var edit = "Edit"
    /// `ui.common.save`
    public var save = "Save"
    /// `ui.panel.config.core.section.core.core_config.update_units_label`
    public var generalUpdateUnitsLabel = "Update the unit of all sensors"
    /// `…core_config.update_units_text_1`
    public var generalUpdateUnitsText1 = "The unit system has been changed, and the unit of some sensors like "
        + "distance and speed can be updated."
    /// `…core_config.update_units_text_2`
    public var generalUpdateUnitsText2 = "The unit of sensors where the unit has been edited from the UI or which "
        + "can't be edited from the UI will not be updated."
    /// `…core_config.update_units_text_3`
    public var generalUpdateUnitsText3 = "Note: The unit of temperature sensors is always updated."
    /// `…core_config.update_units_confirm_title`
    public var generalUpdateUnitsConfirmTitle = "The unit of sensors will be updated"
    /// `…core_config.update_units_confirm_text`
    public var generalUpdateUnitsConfirmText = "The unit system has been changed, and the unit of some sensors "
        + "like distance and speed will be updated."
    /// `…core_config.update_units_confirm_update`
    public var generalUpdateUnitsConfirmUpdate = "Update"
    /// `…core_config.find_currency_value`
    public var generalFindCurrencyValue = "Find my ISO code"

    // MARK: Restart (`ui.dialogs.restart.*`)

    /// `ui.dialogs.restart.heading`
    public var restartHeading = "Restart Home Assistant"
    /// `ui.dialogs.restart.more_options`
    public var restartMoreOptions = "More options"
    /// `ui.dialogs.restart.backup_in_progress`
    public var restartBackupInProgress = "A backup is currently being created. The action will automatically "
        + "proceed once the backup process is complete."
    /// `ui.dialogs.restart.upload_in_progress`
    public var restartUploadInProgress = "A backup upload is currently in progress. The action will automatically "
        + "proceed once the upload process is complete."
    /// `ui.dialogs.restart.restore_in_progress`
    public var restartRestoreInProgress = "A backup restore is currently in progress. The action will "
        + "automatically proceed once the restore process is complete."
    /// `ui.dialogs.restart.wait_for_backup`
    public var restartWaitForBackup = "Wait for the backup creation to finish"
    /// `ui.dialogs.restart.wait_for_upload`
    public var restartWaitForUpload = "Wait for backup upload to finish"
    /// `ui.dialogs.restart.wait_for_restore`
    public var restartWaitForRestore = "Wait for backup restore to finish"
    /// `ui.dialogs.restart.interrupt_automations`
    public var restartInterruptAutomations = "The following automations and scripts are currently running and will "
        + "be interrupted:"
    /// `ui.dialogs.restart.no_interrupt_automations`
    public var restartNoInterruptAutomations = "No automations or scripts are currently running."
    /// `ui.dialogs.restart.reload.title`
    public var restartReloadTitle = "Quick reload"
    /// `ui.dialogs.restart.reload.description`
    public var restartReloadDescription = "Loads new YAML configurations without a restart."
    /// `ui.dialogs.restart.reload.reloading`
    public var restartReloading = "Reloading configuration"
    /// `ui.dialogs.restart.reload.failed`
    public var restartReloadFailed = "Failed to reload configuration"
    /// `ui.dialogs.restart.<action>.title`
    public var restartTitle: (RestartAction) -> String = { action in
        switch action {
        case .restart: "Restart Home Assistant"
        case .reboot: "Reboot system"
        case .shutdown: "Shut down system"
        case .restartSafeMode: "Restart Home Assistant in safe mode"
        }
    }

    /// `ui.dialogs.restart.<action>.description`
    public var restartDescription: (RestartAction) -> String = { action in
        switch action {
        case .restart: "Interrupts all running automations and scripts."
        case .reboot: "Restarts the system running Home Assistant and all apps."
        case .shutdown: "Shuts down the system running Home Assistant and all apps."
        case .restartSafeMode:
            "Restarts Home Assistant without loading any custom integrations and community frontend modules."
        }
    }

    /// `ui.dialogs.restart.<action>.confirm_title`
    public var restartConfirmTitle: (RestartAction) -> String = { action in
        switch action {
        case .restart: "Restart Home Assistant?"
        case .reboot: "Reboot system?"
        case .shutdown: "Shut down system?"
        case .restartSafeMode: "Restart Home Assistant in safe mode?"
        }
    }

    /// `ui.dialogs.restart.<action>.confirm_description`
    public var restartConfirmDescription: (RestartAction) -> String = { action in
        switch action {
        case .restart: "All integrations will be reloaded."
        case .reboot: "This will reboot the complete system which includes Home Assistant and all apps."
        case .shutdown: "This will shut down the complete system which includes Home Assistant and all apps."
        case .restartSafeMode:
            "This will restart Home Assistant without loading any custom integrations and community frontend "
                + "modules."
        }
    }

    /// `ui.dialogs.restart.<action>.confirm_action`, or `confirm_action_backup` when a backup is
    /// waited for first.
    public var restartConfirmAction: (RestartAction, _ waitsForBackup: Bool) -> String = { action, waits in
        switch action {
        case .restart, .restartSafeMode: waits ? "Wait and restart" : "Restart"
        case .reboot: waits ? "Wait and reboot" : "Reboot"
        case .shutdown: waits ? "Wait and shut down" : "Shut down"
        }
    }

    /// `ui.dialogs.restart.<action>.failed`
    public var restartFailed: (RestartAction) -> String = { action in
        switch action {
        case .restart, .restartSafeMode: "Failed to restart Home Assistant"
        case .reboot: "Failed to reboot system"
        case .shutdown: "Failed to shut down system"
        }
    }

    /// `ui.dialogs.restart.<action>.action_toast`: what is said while the host goes away.
    public var restartHostActionProgress: (RestartAction) -> String = { action in
        action == .shutdown ? "Shutting down system" : "Rebooting system"
    }

    // MARK: System information and startup times (`ui.panel.config.repairs.*`, `ui.dialogs.*`)

    /// `ui.panel.config.repairs.system_information`
    public var systemInformation = "System information"
    /// `ui.panel.config.repairs.integration_startup_time`
    public var integrationStartupTime = "Integration startup times"
    /// `ui.dialogs.unhealthy.title`
    public var unhealthyTitle = "Your installation is unhealthy"
    /// `ui.dialogs.unsupported.title`
    public var unsupportedTitle = "You are running an unsupported installation"
    /// `ui.panel.config.common.learn_more`
    public var learnMore = "Learn more"
    /// `ui.panel.config.system_health.core_stats`
    public var coreStats = "Core metrics"
    /// `ui.panel.config.system_health.supervisor_stats`
    public var supervisorStats = "Supervisor metrics"
    /// `ui.panel.config.system_health.cpu_usage`
    public var cpuUsage = "Processor usage"
    /// `ui.panel.config.system_health.ram_usage`
    public var ramUsage = "Memory usage"
    /// `ui.panel.config.info.system_health.manage`
    public var healthManage = "Manage"
    /// `ui.panel.config.info.system_health.more_info`
    public var healthMoreInfo = "more info"
    /// `ui.panel.config.repairs.copy`
    public var healthCopy = "Copy"
    /// `ui.common.copied_clipboard`
    public var copiedToClipboard = "Copied to clipboard"

    // MARK: Labs (`ui.panel.config.labs.*`)

    /// `ui.panel.config.labs.caption`
    public var labsTitle = "Labs"
    /// `ui.panel.config.labs.custom_integration`
    public var labsCustomIntegration = "Custom integration"
    /// `ui.panel.config.labs.intro_title`
    public var labsIntroTitle = "Home Assistant Labs"
    /// `ui.panel.config.labs.intro_subtitle`
    public var labsIntroSubtitle = "Preview upcoming features"
    /// `ui.panel.config.labs.intro_description`
    public var labsIntroDescription = "Home Assistant Labs lets you preview new features we're actively working "
        + "on. These features are stable and fully functional, but may not yet include the complete feature set we "
        + "envision. We're still refining the design and approach based on your feedback."
    /// `ui.panel.config.labs.intro_warning`
    public var labsIntroWarning = "Preview features may change or be replaced with different solutions in future "
        + "releases."
    /// `ui.panel.config.labs.empty.title`
    public var labsEmptyTitle = "No preview features available"
    /// `ui.panel.config.labs.empty.description`
    public var labsEmptyDescription = "There are currently no preview features available to try. Check back in "
        + "future releases for new features!"
    /// `ui.panel.config.labs.provide_feedback`
    public var labsProvideFeedback = "Provide feedback"
    /// `ui.panel.config.labs.report_issue`
    public var labsReportIssue = "Report issue"
    /// `ui.panel.config.labs.enable`
    public var labsEnable = "Enable"
    /// `ui.panel.config.labs.disable`
    public var labsDisable = "Disable"
    /// `ui.panel.config.labs.enable_title`
    public var labsEnableTitle = "Enable preview feature?"
    /// `ui.panel.config.labs.enable_confirmation`
    public var labsEnableConfirmation = "This preview feature is stable but may evolve based on feedback. "
        + "Enabling it may affect your setup, and changes may persist after disabling."
    /// `ui.panel.config.labs.disable_title`
    public var labsDisableTitle = "Disable preview feature?"
    /// `ui.panel.config.labs.disable_confirmation`
    public var labsDisableConfirmation = "This will disable the preview feature, but changes made while it was "
        + "active may still affect your setup."
    /// `ui.panel.config.labs.enable_failed`
    public var labsEnableFailed: (_ error: String) -> String = { "Enabling preview feature failed: \($0)" }
    /// `ui.panel.config.labs.disable_failed`
    public var labsDisableFailed: (_ error: String) -> String = { "Disabling preview feature failed: \($0)" }
    /// `ui.panel.config.labs.progress.creating_backup`
    public var labsCreatingBackup = "Creating backup"
    /// `ui.panel.config.labs.progress.backing_up_before_enabling`
    public var labsBackingUpBeforeEnabling = "Home Assistant is being backed up before enabling the Home "
        + "Assistant Labs preview feature"
    /// `ui.panel.config.labs.create_backup.automatic`
    public var labsBackupAutomatic = "Automatic backup before enabling"
    /// `ui.panel.config.labs.create_backup.automatic_description_last`
    public var labsBackupAutomaticLast: (_ relativeTime: String) -> String = { "Last automatic backup \($0)." }
    /// `ui.panel.config.labs.create_backup.automatic_description_none`
    public var labsBackupAutomaticNone = "No automatic backup yet."
    /// `ui.panel.config.labs.create_backup.manual`
    public var labsBackupManual = "Create manual backup before enabling"
    /// `ui.panel.config.labs.create_backup.manual_description`
    public var labsBackupManualDescription = "Includes Home Assistant settings and history."

    // MARK: AI (`ui.panel.config.ai.*`, `ui.panel.config.ai_task.*`)

    /// `ui.panel.config.ai.caption`
    public var aiTitle = "AI"
    /// `ui.panel.config.ai_task.header`
    public var aiTaskHeader = "AI suggestions"
    /// `ui.panel.config.ai_task.description`, without the button's icon.
    public var aiTaskDescription = "Home Assistant can use generative AI to help you with tasks. Look for the "
        + "button with the sparkle icon throughout Home Assistant to get suggestions. Select an AI task entity to "
        + "use this feature."
    /// `ui.panel.config.ai_task.gen_data_header`
    public var aiGenDataHeader = "Data generation tasks"
    /// `ui.panel.config.ai_task.gen_data_description`
    public var aiGenDataDescription = "Suggest automation names."
    /// `ui.panel.config.ai_task.gen_image_header`
    public var aiGenImageHeader = "Image generation tasks"
    /// `ui.panel.config.ai_task.gen_image_description`
    public var aiGenImageDescription = "Generate images."
    /// `ui.panel.config.ai_task.evaluate_header`
    public var aiEvaluateHeader = "Decisions"
    /// `ui.panel.config.ai_task.evaluate_description`
    public var aiEvaluateDescription = "Evaluate questions."
    /// `ui.components.entity.entity-picker.clear`, the choice of no entity.
    public var aiNone = "None"

    // MARK: Model Context Protocol, on the AI page (`ui.panel.config.mcp.*`)

    /// `ui.panel.config.mcp.header`
    public var mcpTitle = "Model Context Protocol"
    /// `ui.panel.config.mcp.description`; the documentation's words are its link.
    public var mcpDescription: (_ documentation: String) -> String = {
        "Add one of the URLs below to your AI app. See the \($0) for app-specific instructions."
    }

    /// `ui.panel.config.mcp.description_disabled`; the documentation's words are its link.
    public var mcpDescriptionDisabled: (_ documentation: String) -> String = {
        "See the \($0) to learn how to connect your AI app to Home Assistant."
    }

    /// `ui.panel.config.mcp.documentation`
    public var mcpDocumentation = "documentation"
    /// `ui.panel.config.mcp.enable`
    public var mcpEnable = "Enable"
    /// `ui.panel.config.mcp.disable`
    public var mcpDisable = "Disable"
    /// `ui.panel.config.mcp.disable_confirm_title`
    public var mcpDisableTitle = "Disable the Model Context Protocol server?"
    /// `ui.panel.config.mcp.disable_confirm_text`
    public var mcpDisableText = "AI apps connected to the server will lose access to Home Assistant."
    /// `ui.panel.config.mcp.your_api_header`
    public var mcpMainURL = "Main URL"
    /// `ui.panel.config.mcp.apis_header`
    public var mcpIndividualURLs = "Individual URLs"
    /// `ui.panel.config.mcp.copy_url`
    public var mcpCopyURL = "Copy URL"
    /// `ui.panel.config.mcp.configure`
    public var mcpConfigure = "Configure"
    /// `ui.panel.config.mcp.error_load`
    public var mcpLoadError = "Failed to load the Model Context Protocol configuration"
    /// `ui.panel.config.mcp.error_enable`
    public var mcpEnableError = "Failed to enable the Model Context Protocol server"
    /// `ui.panel.config.mcp.error_delete_entry`
    public var mcpDisableError = "Failed to disable the Model Context Protocol server"
    /// `ui.panel.config.integrations.config_entry.disable_error`
    public var mcpEnableEntryError = "Enabling or disabling of the integration failed"
    /// `ui.panel.config.integrations.config_entry.enable_restart_confirm`
    public var mcpEnableRestart = "Restart Home Assistant to finish enabling this integration"

    // MARK: Entity ID format (`ui.panel.config.entity_id_format.*`)

    /// `ui.panel.config.entity_id_format.caption`
    public var entityIdFormatTitle = "Entity ID format"
    /// `ui.panel.config.entity_id_format.card.header`
    public var entityIdFormatHeader = "Entity ID format for new entities"
    /// `ui.panel.config.entity_id_format.card.description`
    public var entityIdFormatDescription = "Entity IDs are used to reference entities in automations, scripts, "
        + "and dashboards. This format only applies when a new ID is created. Using it is optional, and you can "
        + "still rename each entity's ID afterwards in its settings. Parts without a value are omitted from the "
        + "entity ID."
    /// `ui.panel.config.entity_id_format.card.editor.label`
    public var entityIdFormatLabel = "Format"
    /// `ui.panel.config.entity_id_format.card.editor.add`
    public var entityIdFormatAdd = "Add"
    /// `ui.panel.config.entity_id_format.card.preview`
    public var entityIdFormatExamples = "Examples"
    /// `ui.panel.config.entity_id_format.card.preview_error`
    public var entityIdFormatPreviewError = "Failed to generate preview"
    /// `ui.panel.config.entity_id_format.card.unused_part`
    public var entityIdFormatUnusedPart: (_ name: String) -> String = { "\($0) (not used in format)" }
    /// `ui.panel.config.entity_id_format.card.reset`
    public var entityIdFormatReset = "Reset to default"
    /// `ui.components.entity.entity-name-picker.types.*`, by the part's raw value.
    public var entityIdParts = [
        "floor": "Floor", "area": "Area", "parent_device": "Parent device", "device": "Device", "entity": "Entity",
    ]
    /// `ui.panel.config.entity_id_format.card.examples.*`: the two entities the format is shown on.
    public var entityIdExamples = [
        EntityIdExample(name: "Thermostat", parts: [
            .floor: "Ground floor", .area: "Living room", .device: "Thermostat", .entity: "Temperature",
        ]),
        EntityIdExample(name: "Power strip", parts: [
            .floor: "First floor", .area: "Office", .parentDevice: "Power strip", .device: "Outlet 1",
            .entity: "Power",
        ]),
    ]
    public init() {}
}
