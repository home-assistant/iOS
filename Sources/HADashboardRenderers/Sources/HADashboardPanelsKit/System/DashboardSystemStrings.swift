import Foundation

/// The words of the system's settings pages, the dashboards' and voice assistants' settings, and
/// the developer tools, in English unless the host hands translations in through
/// ``DashboardPanelStrings/system``. A value with arguments is a function of them.
///
/// The English is the frontend's (`src/translations/en.json`), key by key.
public struct DashboardSystemStrings {
    // MARK: The system's list (`ha-config-system-navigation`)

    /// `ui.panel.config.dashboard.system.main`
    public var systemTitle = "System"
    /// `ui.panel.config.system_dashboard.restart_homeassistant`
    public var restartHomeAssistant = "Restart Home Assistant"
    /// `ui.panel.config.core.caption`
    public var generalTitle = "Home information"
    /// `ui.panel.config.core.description`
    public var generalDescription = "Name, location, and regional settings"
    /// `ui.panel.config.updates.caption`
    public var updatesTitle = "Updates"
    /// `ui.panel.config.updates.description`
    public var updatesDescription = "Manage updates of Home Assistant, apps, and devices"
    /// `ui.panel.config.repairs.caption`
    public var repairsTitle = "Repairs"
    /// `ui.panel.config.repairs.description`
    public var repairsDescription = "Find and fix issues with your Home Assistant instance"
    /// `ui.panel.config.logs.caption`
    public var logsTitle = "Logs"
    /// `ui.panel.config.logs.description`
    public var logsDescription = "View and search logs to diagnose issues"
    /// `ui.panel.config.backup.caption`
    public var backupsTitle = "Backups"
    /// `ui.panel.config.backup.description`: "Last backup {relative_time}"
    public var backupsDescription: (String) -> String = { "Last backup \($0)" }
    /// `ui.panel.config.backup.description_no_backup`
    public var backupsDescriptionNoBackup = "Manage backups and restore Home Assistant to a previous state"
    /// `ui.panel.config.entity_id_format.caption`
    public var entityIdFormatTitle = "Entity ID format"
    /// `ui.panel.config.entity_id_format.description`
    public var entityIdFormatDescription = "Manage the format of newly created entity IDs"
    /// `ui.panel.config.analytics.caption`
    public var analyticsTitle = "Analytics"
    /// `ui.panel.config.analytics.description`
    public var analyticsDescription = "Learn how to share data to improve Home Assistant"
    /// `ui.panel.config.ai.caption`
    public var aiTitle = "AI"
    /// `ui.panel.config.ai.description`
    public var aiDescription = "Configure AI suggestions, task preferences, and the Model Context Protocol server"
    /// `ui.panel.config.labs.caption`
    public var labsTitle = "Labs"
    /// `ui.panel.config.labs.description`
    public var labsDescription = "Preview new features"
    /// `ui.panel.config.network.caption`
    public var networkTitle = "Network"
    /// `ui.panel.config.network.description`: "External access {state}"
    public var networkDescription: (String) -> String = { "External access \($0)" }
    /// `ui.panel.config.network.enabled`
    public var networkEnabled = "enabled"
    /// `ui.panel.config.network.disabled`
    public var networkDisabled = "disabled"
    /// `ui.panel.config.storage.caption`
    public var storageTitle = "Storage"
    /// `ui.panel.config.storage.description`: "{percent_used} used - {free_space} free"
    public var storageDescription: (String, String) -> String = { "\($0) used - \($1) free" }
    /// `ui.panel.config.hardware.caption`
    public var hardwareTitle = "Hardware"
    /// `ui.panel.config.hardware.description`
    public var hardwareDescription = "Configure your hub and connected hardware"

    /// `ui.dialogs.restart.reload.title`
    public var restartQuickReload = "Quick reload"
    /// `ui.dialogs.restart.reload.description`
    public var restartQuickReloadDescription = "Loads new YAML configurations without a restart."
    /// `ui.dialogs.restart.restart.description`
    public var restartDescription = "Interrupts all running automations and scripts."
    /// `ui.dialogs.restart.restart.confirm_title`
    public var restartConfirmTitle = "Restart Home Assistant?"
    /// `ui.dialogs.restart.restart.confirm_description`
    public var restartConfirmDescription = "All integrations will be reloaded."
    /// `ui.dialogs.restart.restart.confirm_action`
    public var restartConfirmAction = "Restart"

    // MARK: Settings (`ha-config-dashboard`)

    /// `ui.panel.config.repairs.title`: "{count} repairs"
    public var summaryRepairs: (Int) -> String = { $0 == 1 ? "\($0) repair" : "\($0) repairs" }
    /// `ui.panel.config.updates.title`: "{count} updates"
    public var summaryUpdates: (Int) -> String = { $0 == 1 ? "\($0) update" : "\($0) updates" }
    /// `ui.panel.config.repairs.more_repairs`
    public var summaryShowAllRepairs = "Show all repairs"
    /// `ui.panel.config.updates.more_updates`
    public var summaryShowAllUpdates = "Show all updates"

    // MARK: Home information (`ha-config-section-general`)

    /// `ui.panel.config.core.section.core.home_name_card.header`
    public var generalHomeName = "Home name"
    /// `ui.panel.config.core.section.core.core_config.location_name`
    public var generalName = "Name"
    /// `ui.common.save`
    public var generalSave = "Save"
    /// `ui.panel.config.core.section.core.location_card.header`
    public var generalLocation = "Location"
    /// `ui.panel.config.core.section.core.core_config.latitude`
    public var generalLatitude = "Latitude"
    /// `ui.panel.config.core.section.core.core_config.longitude`
    public var generalLongitude = "Longitude"
    /// `ui.panel.config.core.section.core.core_config.edit_location_description`
    public var generalEditLocationDescription = "Location can be changed in zone settings"
    /// `ui.panel.config.core.section.core.regional_settings_card.header`
    public var generalRegion = "Region"
    /// `ui.panel.config.core.section.core.core_config.time_zone`
    public var generalTimeZone = "Time zone"
    /// `ui.panel.config.core.section.core.core_config.elevation`
    public var generalElevation = "Elevation above sea level"
    /// `ui.panel.config.core.section.core.core_config.elevation_meters`
    public var generalElevationMeters = "meters"
    /// `ui.panel.config.core.section.core.core_config.unit_system`
    public var generalUnitSystem = "Unit system"
    /// `ui.panel.config.core.section.core.core_config.unit_system_metric`
    public var generalUnitSystemMetric = "Metric"
    /// `ui.panel.config.core.section.core.core_config.unit_system_us_customary`
    public var generalUnitSystemUSCustomary = "US customary"
    /// `ui.panel.config.core.section.core.core_config.metric_example`
    public var generalMetricExample = "Celsius, kilograms"
    /// `ui.panel.config.core.section.core.core_config.us_customary_example`
    public var generalUSCustomaryExample = "Fahrenheit, pounds"
    /// `ui.panel.config.core.section.core.core_config.currency`
    public var generalCurrency = "Currency"
    /// `ui.panel.config.core.section.core.core_config.country`
    public var generalCountry = "Country"
    /// `ui.panel.config.core.section.core.core_config.language`
    public var generalLanguage = "Language"
    /// `ui.panel.config.core.section.core.core_config.edit_requires_storage`
    public var generalEditRequiresStorage = "You cannot change these settings in the UI, as you have config stored in "
        + "'configuration.yaml' under the 'homeassistant' key."

    // MARK: About (`ha-config-info`)

    /// `ui.panel.config.info.caption`
    public var aboutTitle = "About"
    /// `ui.panel.config.info.installation_method`
    public var aboutInstallationMethod = "Installation method"
    /// `ui.panel.config.info.frontend_version_label`
    public var aboutFrontend = "Frontend"
    /// `ui.panel.config.info.external_app_version`
    public var aboutCompanionApp = "Companion app"
    /// `ui.panel.config.info.proud_part_of`
    public var aboutProudPartOf = "Proud part of"
    /// `ui.panel.config.info.developed_by`
    public var aboutDevelopedBy = "Developed by a bunch of awesome people."
    /// `ui.panel.config.info.license`
    public var aboutLicense = "Published under the Apache 2.0 license"
    /// `ui.panel.config.info.items.change_log`
    public var aboutChangeLog = "Changelog"
    /// `ui.panel.config.info.items.thanks`
    public var aboutThanks = "Thanks to"
    /// `ui.panel.config.info.items.merch`
    public var aboutMerch = "Merchandise"
    /// `ui.panel.config.info.items.feature`
    public var aboutFeature = "Feature requests"
    /// `ui.panel.config.info.items.bug`
    public var aboutBug = "Bug reports"
    /// `ui.panel.config.info.items.help`
    public var aboutHelp = "Help"
    /// `ui.panel.config.info.items.license`
    public var aboutLicenseLink = "License"

    // MARK: Logs (`ha-config-logs`, `system-log-card`, `dialog-system-log-detail`)

    /// `ui.panel.config.logs.search`
    public var logsSearch = "Search logs"
    /// `ui.panel.config.logs.no_issues`
    public var logsNoIssues = "There are no new issues!"
    /// `ui.panel.config.logs.clear`
    public var logsClear = "Clear"
    /// `ui.panel.config.logs.custom_integration`
    public var logsCustomIntegration = "custom integration"
    /// `ui.panel.config.logs.error_from_custom_integration`
    public var logsErrorFromCustomIntegration = "This log entry is from a custom integration."
    /// `ui.panel.config.logs.multiple_messages`: "message first occurred at {time} and shows up {counter} times"
    public var logsMultipleMessages: (String, Int) -> String = {
        "message first occurred at \($0) and shows up \($1) times"
    }

    /// `ui.panel.config.logs.details`: "Log details ({level})"
    public var logsDetails: (String) -> String = { "Log details (\($0))" }
    /// `ui.panel.config.logs.level.critical`
    public var logsLevelCritical = "CRITICAL"
    /// `ui.panel.config.logs.level.error`
    public var logsLevelError = "ERROR"
    /// `ui.panel.config.logs.level.warning`
    public var logsLevelWarning = "WARNING"
    /// `ui.panel.config.logs.level.info`
    public var logsLevelInfo = "INFO"
    /// `ui.panel.config.logs.level.debug`
    public var logsLevelDebug = "DEBUG"
    /// `ui.panel.config.logs.level_filter.caption`
    public var logsLevelFilter = "Level"
    /// `ui.panel.config.logs.detail.logger`
    public var logsLogger = "Logger"
    /// `ui.panel.config.logs.detail.source`
    public var logsSource = "Source"
    /// `ui.components.related-items.integration`
    public var logsIntegration = "Integration"
    /// `ui.panel.config.logs.detail.first_occurred`
    public var logsFirstOccurred = "First occurred"
    /// `ui.panel.config.logs.detail.number_of_occurrences`
    public var logsOccurrences: (Int) -> String = { $0 == 1 ? "\($0) occurrence" : "\($0) occurrences" }
    /// `ui.panel.config.logs.detail.last_logged`
    public var logsLastLogged = "Last logged"
    /// `ui.panel.config.logs.show_full_logs`
    public var logsShowRaw = "Show raw logs"
    /// `ui.panel.config.logs.loading_log`
    public var logsLoadingLog = "Loading log…"
    /// `ui.panel.config.logs.copy`
    public var logsCopy = "Copy log entry"

    // MARK: Network (`ha-config-section-network`)

    /// `ui.panel.config.url.caption`
    public var networkURLTitle = "Home Assistant URL"
    /// `ui.panel.config.url.external_url_label`
    public var networkExternalURL = "Internet"
    /// `ui.panel.config.url.internal_url_label`
    public var networkInternalURL = "Local network"
    /// `ui.panel.config.url.internal_url_automatic`
    public var networkAutomatic = "Automatic"
    /// `ui.panel.config.url.external_use_ha_cloud`
    public var networkUseCloud = "Use Home Assistant Link"
    /// `ui.panel.config.network.network_adapter`
    public var networkAdapter = "Network adapter"
    /// `ui.panel.config.network.network_adapter_info`
    public var networkAdapterInfo = "Configure which network adapters integrations will use. A restart is required "
        + "for these settings to apply."
    /// `ui.panel.config.network.adapter.auto_configure`
    public var networkAutoConfigure = "Autoconfigure"
    /// `ui.panel.config.network.adapter.detected`
    public var networkDetected = "Detected"
    /// `ui.panel.config.network.ip_information`
    public var networkIPInformation = "IP information"
    /// `ui.panel.config.network.discovery.title`
    public var networkDiscoveryTitle = "Network discovery"
    /// `ui.panel.config.network.discovery.description`
    public var networkDiscoveryDescription = "Explore what data Home Assistant can see on the network."
    /// `ui.panel.config.network.discovery.dhcp`
    public var networkDHCP = "DHCP browser"
    /// `ui.panel.config.network.discovery.dhcp_info`
    public var networkDHCPInfo = "Show devices detected using methods like DHCP, ARP+PTR lookups, and router-based "
        + "device trackers."
    /// `ui.panel.config.network.discovery.ssdp`
    public var networkSSDP = "SSDP browser"
    /// `ui.panel.config.network.discovery.ssdp_info`
    public var networkSSDPInfo = "Show devices discovered using SSDP/UPnP."
    /// `ui.panel.config.network.discovery.zeroconf`
    public var networkZeroconf = "Zeroconf browser"
    /// `ui.panel.config.network.discovery.zeroconf_info`
    public var networkZeroconfInfo = "Show services discovered using mDNS. Does not include services unknown to Home "
        + "Assistant."

    // MARK: Storage (`ha-config-section-storage`)

    /// `ui.panel.config.storage.used_space`
    public var storageUsedSpace = "Storage"
    /// `ui.panel.config.storage.detailed_description`: "{used} of {total} used"
    public var storageDetailed: (String, String) -> String = { "\($0) of \($1) used" }
    /// `ui.panel.config.storage.segments.used`
    public var storageUsed = "Used space"
    /// `ui.panel.config.storage.segments.free`
    public var storageFree = "Free space"
    /// `ui.panel.config.storage.lifetime`
    public var storageLifetime = "Lifetime"
    /// `ui.panel.config.storage.lifetime_description`: "{lifetime} used"
    public var storageLifetimeDescription: (String) -> String = { "\($0) used" }
    /// `ui.panel.config.storage.lifetime_used_description`
    public var storageLifetimeInfo = "The drive’s wear level is shown as a percentage, based on endurance indicators "
        + "reported by the device via NVMe SMART or eMMC lifetime estimate fields."

    /// `ui.panel.config.storage.database.title`
    public var databaseTitle = "Database"
    /// `ui.panel.config.storage.database.description`
    public var databaseDescription = "See which tables, entities and statistics use the most space in the database."
    /// `ui.panel.config.storage.database.analyzing`
    public var databaseAnalyzing = "Analyzing the database, this can take a while on a large database..."
    /// `ui.panel.config.storage.database.calculate`
    public var databaseCalculate = "Calculate"
    /// `ui.panel.config.storage.database.recalculate`
    public var databaseRecalculate = "Recalculate"
    /// `ui.panel.config.storage.database.as_of`: "as of {time}"
    public var databaseAsOf: (String) -> String = { "as of \($0)" }
    /// `ui.panel.config.storage.database.columns.size`
    public var databaseSize = "Size"
    /// `ui.panel.config.storage.database.unused_space`
    public var databaseUnusedSpace = "Unused space"
    /// `ui.panel.config.storage.database.wal`: "plus {size} write-ahead log"
    public var databaseWAL: (String) -> String = { "plus \($0) write-ahead log" }
    /// `ui.panel.config.storage.database.unknown`
    public var databaseUnknown = "Without a known entity or statistic"

    // MARK: Hardware (`ha-config-hardware`)

    /// `ui.panel.config.hardware.generic_hardware`
    public var hardwareGeneric = "Generic hardware"
    /// `ui.panel.config.hardware.documentation`
    public var hardwareDocumentation = "Documentation"
    /// `ui.panel.config.hardware.documentation_description`
    public var hardwareDocumentationDescription = "Find extra information about your device"
    /// `ui.panel.config.hardware.system_hardware.title`
    public var hardwareSystemHardware = "System hardware"
    /// `ui.panel.config.hardware.system_hardware.search`
    public var hardwareSearch = "Search hardware"
    /// `ui.panel.config.hardware.system_hardware.name`
    public var hardwareName = "Name"
    /// `ui.panel.config.hardware.system_hardware.subsystem`
    public var hardwareSubsystem = "Subsystem"
    /// `ui.panel.config.hardware.system_hardware.device_path`
    public var hardwareDevicePath = "Device path"
    /// `ui.panel.config.hardware.system_hardware.id`
    public var hardwareId = "ID"
    /// `ui.panel.config.hardware.system_hardware.attributes`
    public var hardwareAttributes = "Attributes"

    // MARK: Backups (`ha-config-backup-overview`, `ha-config-backup-details`)

    /// `ui.panel.config.backup.overview.summary.backup_success_heading`
    public var backupSuccessHeading = "Backed up"
    /// `ui.panel.config.backup.overview.summary.last_successful_backup_description`
    public var backupLastSuccessful: (String, Int) -> String = { time, count in
        "Last successful automatic backup \(time) and stored in \(count) \(count == 1 ? "location" : "locations")."
    }

    /// `ui.panel.config.backup.overview.summary.last_backup_failed_heading`
    public var backupFailedHeading = "Last automatic backup failed"
    /// `ui.panel.config.backup.overview.summary.last_backup_failed_description`
    public var backupFailedDescription: (String) -> String = {
        "The last automatic backup triggered \($0) wasn't successful."
    }

    /// `ui.panel.config.backup.overview.summary.no_backup_heading`
    public var backupNoBackupHeading = "No automatic backup available"
    /// `ui.panel.config.backup.overview.summary.no_backup_description`
    public var backupNoBackupDescription = "You have no automatic backups yet."
    /// `ui.panel.config.backup.overview.summary.next_automatic_backup`: "Next automatic backup {day} at {time}"
    public var backupNextAutomatic: (String, String) -> String = { "Next automatic backup \($0) at \($1)" }
    /// `ui.panel.config.backup.overview.summary.no_automatic_backup`
    public var backupNoAutomatic = "No automatic backups scheduled"
    /// `ui.panel.config.backup.overview.summary.today`
    public var backupToday = "today"
    /// `ui.panel.config.backup.overview.summary.tomorrow`
    public var backupTomorrow = "tomorrow"
    /// `ui.panel.config.backup.overview.backups.title`
    public var backupMyBackups = "My backups"
    /// `ui.panel.config.backup.overview.new_backup`
    public var backupNow = "Backup now"
    /// `ui.panel.config.backup.dialogs.new.automatic.title`
    public var backupAutomatic = "Automatic backup"
    /// `ui.panel.config.backup.dialogs.new.automatic.description`
    public var backupAutomaticDescription = "Create a backup with the data and locations you have configured."
    /// `ui.panel.config.backup.dialogs.new.manual.title`
    public var backupManual = "Manual backup"
    /// `ui.panel.config.backup.details.summary.title`
    public var backupDetailsTitle = "Backup"
    /// `ui.panel.config.backup.backup_type`
    public var backupType = "Type"
    /// `ui.panel.config.backup.type.automatic`
    public var backupTypeAutomatic = "Automatic"
    /// `ui.panel.config.backup.type.manual`
    public var backupTypeManual = "Manual"
    /// `ui.panel.config.backup.details.summary.size`
    public var backupSize = "Size"
    /// `ui.panel.config.backup.details.summary.created`
    public var backupCreated = "Created"
    /// `ui.panel.config.backup.details.locations.title`
    public var backupLocations = "Locations"
    /// `ui.panel.config.backup.details.locations.encrypted`
    public var backupEncrypted = "Encrypted"
    /// `ui.panel.config.backup.details.locations.unencrypted`
    public var backupUnencrypted = "Unencrypted"
    /// `ui.panel.config.backup.details.locations.backup_failed`
    public var backupFailed = "Backup failed"
    /// `ui.panel.config.backup.agents.local_agent`
    public var backupThisSystem = "This system"
    /// `ui.panel.config.backup.data_picker.settings_and_history`
    public var backupSettingsAndHistory = "Settings and history"
    /// `ui.panel.config.backup.data_picker.settings`
    public var backupSettings = "Settings"
    /// `ui.panel.config.backup.data_picker.apps`
    public var backupApps = "Apps"
    /// `ui.panel.config.backup.data_picker.media`
    public var backupMedia = "Media"
    /// `ui.panel.config.backup.data_picker.share_folder`
    public var backupShareFolder = "Share folder"
    /// `ui.panel.config.backup.data_picker.ssl`
    public var backupSSL = "SSL certificates"
    /// `ui.panel.config.backup.data_picker.local_apps`
    public var backupLocalApps = "Local apps folder"

    // MARK: Analytics (`ha-config-analytics`)

    /// `ui.panel.config.analytics.header`
    public var analyticsHeader = "Home Assistant"
    /// `ui.panel.config.analytics.intro`
    public var analyticsIntro = "Share anonymized information from your installation to help make Home Assistant "
        + "better and help us convince manufacturers to add local control and privacy-focused features."
    /// `ui.panel.config.analytics.learn_more`
    public var analyticsLearnMore = "Learn how we process your data"
    /// `ui.panel.config.analytics.need_base_enabled`
    public var analyticsNeedBase = "You need to enable basic analytics for this option to be available"
    /// `ui.panel.config.analytics.preferences.base.title`
    public var analyticsBase = "Basic analytics"
    /// `ui.panel.config.analytics.preferences.base.description`
    public var analyticsBaseDescription = "This includes information about your system"
    /// `ui.panel.config.analytics.preferences.usage.title`
    public var analyticsUsage = "Usage"
    /// `ui.panel.config.analytics.preferences.usage.description`
    public var analyticsUsageDescription = "Details of what you use with Home Assistant"
    /// `ui.panel.config.analytics.preferences.statistics.title`
    public var analyticsStatistics = "Statistical data"
    /// `ui.panel.config.analytics.preferences.statistics.description`
    public var analyticsStatisticsDescription = "Counts containing total number of datapoints"
    /// `ui.panel.config.analytics.preferences.diagnostics.title`
    public var analyticsDiagnostics = "Diagnostics"
    /// `ui.panel.config.analytics.preferences.diagnostics.description`
    public var analyticsDiagnosticsDescription = "Share crash reports when unexpected errors occur"

    // MARK: Voice assistants (`ha-config-voice-assistants`)

    /// `ui.panel.config.dashboard.voice_assistants.main`
    public var voiceTitle = "Voice assistants"
    /// `ui.panel.config.voice_assistants.assistants.caption`
    public var voiceAssistants = "Assistants"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.add_assistant`
    public var voiceAddAssistant = "Add assistant"
    /// `ui.panel.config.cloud.account.google.exposed_entities`: "{number} entities exposed"
    public var voiceExposedEntities: (Int) -> String = { $0 == 1 ? "\($0) entity exposed" : "\($0) entities exposed" }
    /// `ui.panel.config.voice_assistants.expose.caption`
    public var voiceExpose = "Expose"
    /// `ui.panel.config.voice_assistants.expose.headers.name`
    public var voiceName = "Name"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.detail.form.language`
    public var voiceLanguage = "Language"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.detail.form.conversation_engine`
    public var voiceConversationAgent = "Conversation agent"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.detail.form.stt_engine`
    public var voiceSpeechToText = "Speech-to-text"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.detail.form.tts_engine`
    public var voiceTextToSpeech = "Text-to-speech"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.detail.form.wake_word_entity`
    public var voiceWakeWord = "Wake word engine"
    /// `ui.panel.config.voice_assistants.assistants.pipeline.detail.steps.conversation.description`
    public var voiceConversationDescription = "The conversation agent is the brains of your assistant and will "
        + "process the incoming text commands."
    /// `ui.components.pipeline-picker.preferred`, without the assistant's name.
    public var voicePreferred = "Preferred assistant"
    /// `ui.components.data-table.search`
    public var search = "Search"

    // MARK: Dashboards (`ha-config-lovelace-dashboards`)

    /// `ui.panel.config.lovelace.dashboards.caption`
    public var dashboardsTitle = "Dashboards"
    /// `ui.panel.config.lovelace.dashboards.picker.type.built_in`
    public var dashboardsBuiltIn = "Built-in"
    /// `ui.panel.config.lovelace.dashboards.picker.type.user_created`
    public var dashboardsUserCreated = "User created"
    /// `ui.panel.config.lovelace.dashboards.picker.headers.require_admin`
    public var dashboardsAdminOnly = "Admin-only"
    /// `ui.panel.config.lovelace.dashboards.picker.headers.sidebar`
    public var dashboardsInSidebar = "In sidebar"
    /// `ui.panel.config.lovelace.dashboards.picker.headers.conf_mode`: what YAML dashboards say.
    public var dashboardsYAML = "YAML"
    /// `ui.panel.config.lovelace.dashboards.picker.add_dashboard`
    public var dashboardsAdd = "Add dashboard"
    /// The built-in dashboards' names, by panel (`panel.*`).
    public var dashboardsPanelTitles = [
        "home": "Overview",
        "light": "Lights",
        "security": "Security",
        "climate": "Climate",
        "energy": "Energy",
        "maintenance": "Maintenance",
    ]

    // MARK: Energy configuration (`ha-config-energy`)

    /// `ui.panel.config.energy.caption`
    public var energyTitle = "Energy"
    /// `ui.panel.config.energy.new_device_info`
    public var energyNewDeviceInfo = "After setting up a new device, it can take up to 2 hours for new data to "
        + "arrive in your energy dashboard."
    /// `ui.panel.config.energy.grid.title`
    public var energyGrid = "Electricity grid"
    /// `ui.panel.config.energy.grid.dialog.energy_from_grid`
    public var energyFromGrid = "Energy imported from grid"
    /// `ui.panel.config.energy.grid.dialog.energy_to_grid`
    public var energyToGrid = "Energy exported to grid"
    /// `ui.panel.config.energy.solar.title`
    public var energySolar = "Solar panels"
    /// `ui.panel.config.energy.solar.sub`
    public var energySolarDescription = "Let Home Assistant monitor your solar panels and give you insight on their "
        + "performance."
    /// `ui.panel.config.energy.battery.title`
    public var energyBattery = "Home battery storage"
    /// `ui.panel.config.energy.battery.dialog.energy_into_battery`
    public var energyIntoBattery = "Energy charged into the battery"
    /// `ui.panel.config.energy.battery.dialog.energy_out_of_battery`
    public var energyOutOfBattery = "Energy discharged from the battery"
    /// `ui.panel.config.energy.gas.title`
    public var energyGas = "Gas consumption"
    /// `ui.panel.config.energy.gas.sub`
    public var energyGasDescription = "Let Home Assistant monitor your gas usage."
    /// `ui.panel.config.energy.water.title`
    public var energyWater = "Water consumption"
    /// `ui.panel.config.energy.water.sub`
    public var energyWaterDescription = "Let Home Assistant monitor your water usage."
    /// `ui.panel.config.energy.device_consumption.title`
    public var energyDevices = "Individual electrical devices"
    /// `ui.panel.config.energy.device_consumption_water.title`
    public var energyWaterDevices = "Individual water devices"
    /// `ui.panel.config.energy.device_consumption_gas.title`
    public var energyGasDevices = "Individual gas devices"

    // MARK: Developer tools (`ha-panel-tools`)

    /// `ui.panel.config.dashboard.tools.main`
    public var toolsTitle = "Tools"
    /// `ui.panel.config.tools.tabs.yaml.title`
    public var toolsYAML = "YAML"
    /// `ui.panel.config.tools.tabs.states.title`
    public var toolsStates = "States"
    /// `ui.panel.config.tools.tabs.actions.title`
    public var toolsActions = "Actions"
    /// `ui.panel.config.tools.tabs.action_history.title`
    public var toolsActionHistory = "Action history"
    /// `ui.panel.config.tools.tabs.templates.title`
    public var toolsTemplate = "Template"
    /// `ui.panel.config.tools.tabs.events.title`
    public var toolsEvents = "Events"
    /// `ui.panel.config.tools.tabs.debug_console.title`
    public var toolsDebugConsole = "Debug console"
    /// `ui.panel.config.tools.tabs.statistics.title`
    public var toolsStatistics = "Statistics"
    /// `ui.panel.config.tools.tabs.assist.tab`
    public var toolsAssist = "Assist"
    /// `ui.panel.config.tools.tabs.yaml.section.validation.heading`
    public var yamlCheckHeading = "Check and restart"
    /// `ui.panel.config.tools.tabs.yaml.section.validation.introduction`
    public var yamlCheckIntroduction = "A basic validation of the configuration is automatically done before "
        + "restarting. The basic validation ensures the YAML configuration doesn't have errors which will prevent "
        + "Home Assistant or any integration from starting. It's also possible to only do the basic validation check "
        + "without restarting."
    /// `ui.panel.config.tools.tabs.yaml.section.validation.check_config`
    public var yamlCheckConfig = "Check configuration"
    /// `ui.panel.config.tools.tabs.yaml.section.validation.valid`
    public var yamlValid = "Configuration will not prevent Home Assistant from starting!"
    /// `ui.panel.config.tools.tabs.yaml.section.validation.invalid`
    public var yamlInvalid = "Configuration invalid!"
    /// `ui.panel.config.tools.tabs.yaml.section.validation.warnings`
    public var yamlWarnings = "Configuration warnings"
    /// `ui.panel.config.tools.tabs.yaml.section.validation.errors`
    public var yamlErrors = "Configuration errors"
    /// `ui.panel.config.tools.tabs.yaml.section.reloading.heading`
    public var yamlReloadHeading = "YAML configuration reloading"
    /// `ui.panel.config.tools.tabs.yaml.section.reloading.introduction`
    public var yamlReloadIntroduction = "Some parts of Home Assistant can reload without requiring a restart. "
        + "Selecting one of the options below will unload their current YAML configuration and load the new one."
    /// `ui.panel.config.tools.tabs.yaml.section.reloading.all`
    public var yamlReloadAll = "All YAML configuration"
    /// `ui.panel.config.tools.tabs.yaml.section.reloading.core`
    public var yamlReloadCore = "Location & customizations"
    /// `ui.panel.config.tools.tabs.yaml.section.reloading.*`: what reloading a domain's YAML reloads,
    /// by the domain (`themes` for the frontend's themes).
    public var yamlReloadNames: [String: String] = [
        "automation": "Automations",
        "command_line": "Command line entities",
        "filesize": "File size entities",
        "filter": "Filter entities",
        "generic": "Generic IP camera entities",
        "generic_thermostat": "Generic thermostat entities",
        "group": "Groups, group entities, and notify services",
        "history_stats": "History stats entities",
        "homekit": "HomeKit",
        "input_boolean": "Input booleans",
        "input_button": "Input buttons",
        "input_datetime": "Input datetimes",
        "input_number": "Input numbers",
        "input_select": "Input selects",
        "input_text": "Input texts",
        "min_max": "Min/max entities",
        "mqtt": "Manually configured MQTT entities",
        "person": "People",
        "ping": "Ping binary sensor entities",
        "rest": "REST entities and notify services",
        "rpi_gpio": "Raspberry Pi GPIO entities",
        "scene": "Scenes",
        "script": "Scripts",
        "smtp": "SMTP notify services",
        "statistics": "Statistics entities",
        "telegram": "Telegram notify services",
        "template": "Template entities",
        "themes": "Themes",
        "timer": "Timers",
        "trend": "Trend entities",
        "universal": "Universal media player entities",
        "zone": "Zones",
    ]
    /// `ui.panel.config.tools.tabs.assist.title`
    public var assistTitle = "Sentences parser"
    /// `ui.panel.config.tools.tabs.assist.description`
    public var assistDescription = "Enter sentences and see how they will be parsed by Home Assistant. Each line "
        + "will be processed as an individual sentence. Intents will not be executed on your instance."
    /// `ui.panel.config.tools.tabs.assist.language`
    public var assistLanguage = "Language"
    /// `ui.panel.config.tools.tabs.assist.download_results`
    public var assistDownload = "Download results"
    /// `ui.common.clear`
    public var assistClear = "Clear"
    /// `ui.panel.config.tools.tabs.assist.sentences`
    public var assistSentences = "Sentences"
    /// `ui.panel.config.tools.tabs.assist.parse_sentences`
    public var assistParse = "Parse sentences"
    /// What the intent a sentence matched is called (`tools-assist`'s "Intent" line).
    public var assistIntent = "Intent"
    /// `ui.panel.config.tools.tabs.assist.no_match`
    public var assistNoMatch = "No intent matched"
    /// `ui.panel.config.tools.tabs.states.entity`
    public var statesEntity = "Entity"
    /// `ui.panel.config.tools.tabs.states.state`
    public var statesState = "State"
    /// `ui.panel.config.tools.tabs.states.attributes`
    public var statesAttributes = "Attributes"
    /// `ui.panel.config.tools.tabs.states.filter_entities`
    public var statesFilter = "Filter entities"
    /// `ui.panel.config.tools.tabs.states.no_entities`
    public var statesNoEntities = "No entities"
    /// `ui.common.more_info`
    public var statesMoreInfo = "More info"
    /// `ui.dialogs.more_info_control.last_changed`
    public var statesLastChanged = "Last changed"
    /// `ui.dialogs.more_info_control.last_updated`
    public var statesLastUpdated = "Last updated"
    /// `ui.panel.config.tools.tabs.states.copy_id`
    public var statesCopyId = "Copy ID to clipboard"
    /// `ui.panel.config.tools.tabs.templates.description`
    public var templateDescription = "Templates let you generate dynamic content from your Home Assistant data, such "
        + "as a notification that lists which lights are on, or a sensor whose value is calculated from several other "
        + "entities."
    /// `ui.panel.config.tools.tabs.templates.editor`
    public var templateEditor = "Template editor"
    /// `ui.panel.config.tools.tabs.templates.result`
    public var templateResult = "Result"
    /// `ui.panel.config.tools.tabs.templates.result_placeholder`
    public var templateResultPlaceholder = "Your template result will appear here."
    /// `ui.panel.config.tools.tabs.templates.result_type`
    public var templateResultType = "Result type"
    /// `ui.panel.config.tools.tabs.templates.reset`
    public var templateReset = "Reset to demo template"
    /// `ui.panel.config.tools.tabs.events.description`
    public var eventsDescription = "Fire an event on the event bus."
    /// `ui.panel.config.tools.tabs.events.type`
    public var eventsType = "Event type"
    /// `ui.panel.config.tools.tabs.events.data`
    public var eventsData = "Event data (YAML, optional)"
    /// `ui.panel.config.tools.tabs.events.fire_event`
    public var eventsFire = "Fire event"
    /// `ui.panel.config.tools.tabs.events.notification_event_fired`
    public var eventsFired: (String) -> String = { "Event \($0) successfully fired!" }
    /// `ui.panel.config.tools.tabs.events.listen_to_events`
    public var eventsListen = "Listen to events"
    /// `ui.panel.config.tools.tabs.events.subscribe_to`
    public var eventsSubscribeTo = "Event to subscribe to"
    /// `ui.panel.config.tools.tabs.events.start_listening`
    public var eventsStartListening = "Start listening"
    /// `ui.panel.config.tools.tabs.events.stop_listening`
    public var eventsStopListening = "Stop listening"
    /// `ui.panel.config.tools.tabs.events.clear_events`
    public var eventsClear = "Clear events"
    /// `ui.panel.config.tools.tabs.events.subscribe_prompt`
    public var eventsSubscribePrompt = "Subscribe to an event type above to see events here."
    /// `ui.panel.config.tools.tabs.events.event_fired`: "Event {name} fired at {time}"
    public var eventsEventFired: (String, String) -> String = { "Event \($0) fired at \($1)" }
    /// `ui.panel.config.tools.tabs.events.documentation`
    public var eventsDocumentation = "Events documentation"
    /// `ui.panel.config.tools.tabs.events.active_listeners`
    public var eventsActiveListeners = "Active listeners"
    /// `ui.panel.config.tools.tabs.events.count_listeners`, without its brackets
    public var eventsListenerCount: (Int) -> String = { "\($0) \($0 == 1 ? "listener" : "listeners")" }
    /// `ui.panel.config.tools.tabs.events.listening_to`
    public var eventsListeningTo = "Listening to"
    /// `ui.panel.config.tools.tabs.events.filter_events`
    public var eventsFilter = "Filter events"
    /// `ui.panel.config.tools.tabs.events.filter_helper`
    public var eventsFilterHelper = "Only capture events containing the filter string."
    /// `ui.panel.config.tools.tabs.events.filter_ignored`
    public var eventsFilterIgnored: (Int) -> String = { "Ignored \($0) events." }
    /// `ui.panel.config.tools.tabs.events.waiting_for_events`
    public var eventsWaiting = "Waiting for events…"
    /// `ui.panel.config.tools.tabs.events.buffer_disclaimer`
    public var eventsBufferDisclaimer: (Int) -> String = { count in
        "Showing the latest \(count) events. Older events are discarded as new ones arrive.\n\n"
            + "Tip: Subscribe to a more specific event type, or use the filter to narrow results."
    }

    /// `ui.panel.config.tools.tabs.actions.description`
    public var actionsDescription = "The actions tool allows you to perform any action available in Home Assistant."
    /// `ui.panel.config.tools.tabs.actions.call_service`
    public var actionsPerform = "Perform action"
    /// `ui.panel.config.tools.tabs.actions.response`
    public var actionsResponse = "Response"
    /// `ui.components.service-picker.action`
    public var actionsAction = "Action"
    /// `ui.panel.config.tools.tabs.actions.accepts_target`
    public var actionsAcceptsTarget = "This action accepts a target, for example: `entity_id: light.bed_light`"
    /// `ui.panel.config.tools.tabs.actions.ui_mode`
    public var actionsUIMode = "UI mode"
    /// `ui.panel.config.tools.tabs.actions.yaml_mode`
    public var actionsYAMLMode = "YAML mode"
    /// `ui.panel.config.tools.tabs.actions.no_template_ui_support`
    public var actionsNoTemplates = "The UI does not support templates, you can still use the YAML editor."
    /// `ui.panel.config.tools.tabs.actions.all_parameters`
    public var actionsAllParameters = "All available parameters"
    /// `ui.panel.config.tools.tabs.actions.yaml_parameters`
    public var actionsYAMLParameters = "Parameters only available in YAML mode"
    /// `ui.panel.config.tools.tabs.actions.fill_example_data`
    public var actionsFillExamples = "Fill example data"
    /// `ui.panel.config.tools.tabs.actions.copy_clipboard_template`
    public var actionsCopyTemplate = "Copy to clipboard as template"
    /// `ui.components.service-control.integration_doc`
    public var actionsIntegrationDocumentation = "Integration documentation"
    /// `ui.notification_toast.action_failed`
    public var actionsFailed: (String) -> String = { "Failed to perform the action \($0)." }
    /// `ui.panel.config.tools.tabs.actions.errors.ui.no_action`
    public var actionsNoAction = "No action selected, please select an action"
    /// `ui.panel.config.tools.tabs.actions.errors.ui.invalid_action`
    public var actionsInvalidAction = "Selected action is invalid, please select a valid action"
    /// `ui.panel.config.tools.tabs.actions.errors.ui.no_target`
    public var actionsNoTarget = "This action requires a target, please select a target from the picker"
    /// `ui.panel.config.tools.tabs.actions.errors.ui.missing_required_field`
    public var actionsMissingField: (String) -> String = {
        "This action requires field \($0), please enter a valid value for \($0)"
    }

    /// `ui.panel.config.tools.tabs.actions.errors.yaml.invalid_yaml`
    public var actionsInvalidYAML = "Action YAML contains syntax errors, please fix the syntax"
    /// `ui.panel.config.tools.tabs.actions.errors.yaml.no_action`
    public var actionsYAMLNoAction = "No action defined, please define an 'action:' key"
    /// `ui.panel.config.tools.tabs.actions.errors.yaml.invalid_action`
    public var actionsYAMLInvalidAction =
        "Defined action is invalid, please provide an action in the format domain.action"
    /// `ui.panel.config.tools.tabs.actions.errors.yaml.no_target`
    public var actionsYAMLNoTarget = "This action requires a target, please define a target 'entity_id', "
        + "'device_id', or 'area_id' under 'target:' or 'data:'"
    /// `ui.panel.config.tools.tabs.actions.errors.yaml.missing_required_field`
    public var actionsYAMLMissingField: (String) -> String = {
        "This action requires field \($0), which must be provided under 'data:'"
    }

    /// `ui.panel.config.tools.tabs.statistics.data_table.statistic_id`
    public var statisticsId = "Statistic ID"
    /// `ui.panel.config.tools.tabs.statistics.data_table.statistics_unit`
    public var statisticsUnit = "Statistics unit"
    /// `ui.panel.config.tools.tabs.statistics.data_table.source`
    public var statisticsSource = "Source"
    /// `ui.panel.config.tools.tabs.statistics.issue`
    public var statisticsIssue = "Issue"
    /// `ui.panel.config.tools.tabs.statistics.no_issue`
    public var statisticsNoIssue = "No issue"
    /// `ui.components.statistics_charts.no_statistics_found`
    public var statisticsNone = "No statistics found."
    /// `ui.panel.config.tools.tabs.statistics.issues.*`, by the issue's type.
    public var statisticsIssues: [String: String] = [
        "units_changed": "The unit of this entity changed.",
        "mean_type_changed": "The mean type of this entity changed.",
        "state_class_removed": "This entity no longer has a state class",
        "entity_not_recorded": "This entity is excluded from being recorded.",
        "entity_no_longer_recorded": "This entity is no longer being recorded.",
        "no_state": "There is no state available for this entity.",
    ]

    // MARK: Common

    /// `ui.common.refresh`
    public var refresh = "Refresh"
    /// `ui.common.loading`
    public var loading = "Loading"
    /// `ui.common.copied_clipboard`
    public var copied = "Copied to clipboard"
    /// What a page says when the server could not be asked.
    public var failedToLoad = "Could not load this page."

    public init() {}
}
