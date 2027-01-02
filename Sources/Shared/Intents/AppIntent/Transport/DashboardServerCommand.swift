import Foundation

/// The commands the native dashboards read from a server, each by its WebSocket name.
///
/// They are what ``AppIntentServerAPI/reply(to:on:data:)`` sends. A command is named here once,
/// so that no intent, loader or view spells one out.
public enum DashboardServerCommand: String, CaseIterable, Sendable {
    /// The configuration of one dashboard.
    case dashboardConfiguration = "lovelace/config"
    case areaRegistry = "config/area_registry/list"
    case floorRegistry = "config/floor_registry/list"
    case deviceRegistry = "config/device_registry/list"
    /// The entity registry, in the reduced form the frontend draws from.
    case entityRegistry = "config/entity_registry/list_for_display"
    /// What the server runs and how it is set up.
    case serverConfiguration = "get_config"
    case currentUser = "auth/current_user"
    /// The panels of the sidebar, the user's dashboards among them.
    case panels = "get_panels"
    /// The icons integrations give their own entities, services and components.
    case icons = "frontend/get_icons"
    case energyPreferences = "energy/get_prefs"
    /// The cost sensors core keeps for energy sources priced by an entity or a number, and the
    /// integrations that forecast solar.
    case energyInfo = "energy/info"
    /// The server's themes, and which it gives everyone.
    case themes = "frontend/get_themes"
    /// The controls the server predicts the user reaches for at this time of day.
    case commonControls = "usage_prediction/common_control"
    /// What the frontend saved for the user under a key: favorites, hidden entities, shortcuts.
    case frontendSystemData = "frontend/get_system_data"
    case repairs = "repairs/list_issues"
    /// The states entities went through over a period.
    case history = "history/history_during_period"
    /// The units a sensor of a device class can be shown in.
    case sensorConvertibleUnits = "sensor/device_class_convertible_units"
    /// The units a number of a device class can be shown in.
    case numberConvertibleUnits = "number/device_class_convertible_units"
    /// The ids entities would have if nobody had changed them.
    case automaticEntityIds = "config/entity_registry/get_automatic_entity_ids"
    /// A script as it was written: its description and the fields it asks for.
    case scriptConfiguration = "script/config"
    /// Where an add-on's interface is served, for whoever may open it.
    case ingressInfo = "supervisor/ingress/info"
    /// A session that lets a web view load an add-on's interface.
    case ingressSession = "supervisor/ingress/session"
    /// Keeps such a session alive, and fails once it has run out.
    case ingressValidateSession = "supervisor/ingress/validate_session"
    /// The Supervisor's own API, which servers from before the three commands above pass
    /// through for administrators.
    case supervisorAPI = "supervisor/api"
    /// Which entities the recorder keeps long-term statistics of, and in what unit.
    case statisticsMetadata = "recorder/get_statistics_metadata"
    /// The statistics of entities over a period: their mean, lowest and highest per stretch.
    case statistics = "recorder/statistics_during_period"
    /// One statistic's figures over a period: its mean, lowest, highest and how much it changed.
    case statisticDuringPeriod = "recorder/statistic_during_period"
    /// What entities did over a period, as the logbook tells it.
    case logbook = "logbook/get_events"
    /// Every state the server holds, in the order it holds them.
    case states = "get_states"
    /// What the frontend saved for the user alone under a key: their language and formats.
    case frontendUserData = "frontend/get_user_data"
    /// What integrations call their entities' states and attributes, in one language.
    case translations = "frontend/get_translations"
    /// What an item (an entity, a device, an area) has to do with.
    case related = "search/related"
    /// One entity's entry in the entity registry, in full.
    case entityRegistryEntry = "config/entity_registry/get"
    /// Changes fields of one entity's entry in the entity registry.
    case updateEntityRegistryEntry = "config/entity_registry/update"
    /// Removes one entity's entry from the entity registry.
    case removeEntityRegistryEntry = "config/entity_registry/remove"
    /// Ignores one of the integrations' issues, or stops ignoring it.
    case ignoreRepairsIssue = "repairs/ignore_issue"
    /// Ignores a device an integration discovered.
    case ignoreConfigFlow = "config_entries/ignore_flow"
    /// Moves an item of a to-do list after another one.
    case moveTodoItem = "todo/item/move"
    /// Adds an event to a calendar.
    case createCalendarEvent = "calendar/event/create"
    /// Changes an event of a calendar, or some occurrences of a repeating one.
    case updateCalendarEvent = "calendar/event/update"
    /// Removes an event of a calendar, or some occurrences of a repeating one.
    case deleteCalendarEvent = "calendar/event/delete"
    case browseMediaPlayer = "media_player/browse_media"
    case browseMediaSource = "media_source/browse_media"
    case resolveMediaSource = "media_source/resolve_media"
    /// Saves what the frontend keeps for the user alone under a key: their language, formats,
    /// theme and default dashboard.
    case setFrontendUserData = "frontend/set_user_data"
    /// The user's own dashboards, as the dashboards' settings list them.
    case lovelaceDashboards = "lovelace/dashboards/list"
    /// The user's sessions and long-lived access tokens.
    case refreshTokens = "auth/refresh_tokens"
    case deleteRefreshToken = "auth/delete_refresh_token"
    /// Deletes the user's sessions or access tokens, all of a type or all of them.
    case deleteAllRefreshTokens = "auth/delete_all_refresh_tokens"
    /// Makes a session expire when unused, or never.
    case setRefreshTokenExpiry = "auth/refresh_token_set_expiry"
    /// Makes a long-lived access token, which the server answers with.
    case createLongLivedAccessToken = "auth/long_lived_access_token"
    /// Changes the password of a user who signs in with one Home Assistant keeps.
    case changePassword = "config/auth_provider/homeassistant/change_password"
    /// Stops a multi-factor authentication module asking the user.
    case deposeMFA = "auth/depose_mfa"
    /// Changes the user's own name and picture (``OwnProfileField``).
    case updateOwnProfile = "person/update_own_profile"
    /// The entity registry in full, the disabled entities among them, as the entities page lists it.
    case fullEntityRegistry = "config/entity_registry/list"
    /// The integrations' entries, of some types only when asked.
    case configEntries = "config_entries/get"
    case labelRegistry = "config/label_registry/list"
    /// The categories of one page's items: automations, scenes, scripts or helpers.
    case categoryRegistry = "config/category_registry/list"
    /// The NFC tags and QR codes Home Assistant knows.
    case tags = "tag/list"
    /// The people set up in the interface and those in YAML.
    case persons = "person/list"
    /// The zones set up in the interface.
    case zones = "zone/list"
    /// The users who can sign in, for administrators.
    case users = "config/auth/list"
    /// An automation as it was written: its description and mode.
    case automationConfiguration = "automation/config"
    /// What the integrations logged at warning or above, grouped.
    case systemLog = "system_log/list"
    /// The server's network adapters and which of them it listens on.
    case network
    /// The addresses the server is reached at.
    case networkURLs = "network/url"
    /// The board the server runs on, as the hardware integrations tell it.
    case hardwareInfo = "hardware/info"
    /// Which entities take the most room in the recorder's database.
    case databaseUsage = "recorder/database_usage"
    /// The backups, and how the automatic ones went.
    case backupInfo = "backup/info"
    /// Makes a backup the way the automatic ones are made.
    case generateBackup = "backup/generate_with_automatic_settings"
    /// What the server shares with Home Assistant's analytics.
    case analytics
    /// Shares, or stops sharing, parts of the analytics.
    case setAnalyticsPreferences = "analytics/preferences"
    /// The Assist pipelines, and which one is preferred.
    case assistPipelines = "assist_pipeline/pipeline/list"
    /// Which entities each voice assistant is given.
    case exposedEntities = "homeassistant/expose_entity/list"
    /// Every action the integrations offer, by domain.
    case services = "get_services"
    /// Runs a sequence of actions, which the developer tools perform an action with.
    case executeScript = "execute_script"
    /// What the recorder keeps long-term statistics of.
    case statisticIds = "recorder/list_statistic_ids"
    /// What is wrong with the statistics the recorder keeps.
    case validateStatistics = "recorder/validate_statistics"
    /// How long each integration took to set up when the server last started.
    case integrationSetupInfo = "integration/setup_info"
    /// Makes an event happen, with its data.
    case fireEvent = "fire_event"
    /// How Assist's own agent understands sentences, without acting on them.
    case debugConversation = "conversation/agent/homeassistant/debug"
    /// Changes how the server is set up: its name, location, units.
    case updateCoreConfiguration = "config/core/update"
    /// What every integration is called and how it is set up, for the list of those to add.
    case integrationDescriptions = "integration/descriptions"
    /// The areas' and floors' editors: an area or a floor is made, changed, deleted, and their order set.
    case createArea = "config/area_registry/create"
    case updateArea = "config/area_registry/update"
    case deleteArea = "config/area_registry/delete"
    case reorderAreas = "config/area_registry/reorder"
    case createFloor = "config/floor_registry/create"
    case updateFloor = "config/floor_registry/update"
    case deleteFloor = "config/floor_registry/delete"
    case reorderFloors = "config/floor_registry/reorder"
    /// The labels' and categories' editors.
    case createLabel = "config/label_registry/create"
    case updateLabel = "config/label_registry/update"
    case deleteLabel = "config/label_registry/delete"
    case createCategory = "config/category_registry/create"
    case updateCategory = "config/category_registry/update"
    case deleteCategory = "config/category_registry/delete"
    /// The tags', people's and zones' editors.
    case createTag = "tag/create"
    case updateTag = "tag/update"
    case deleteTag = "tag/delete"
    case createPerson = "person/create"
    case updatePerson = "person/update"
    case deletePerson = "person/delete"
    case createZone = "zone/create"
    case updateZone = "zone/update"
    case deleteZone = "zone/delete"
    /// The users' page: a user is made, changed, deleted, and given a username and a password.
    case createUser = "config/auth/create"
    case updateUser = "config/auth/update"
    case deleteUser = "config/auth/delete"
    case createCredentials = "config/auth_provider/homeassistant/create"
    case adminChangePassword = "config/auth_provider/homeassistant/admin_change_password"
    case adminChangeUsername = "config/auth_provider/homeassistant/admin_change_username"
    /// A device's page: its name, area and labels, deleting it, the devices linked to it and what it offers
    /// automations.
    case updateDevice = "config/device_registry/update"
    case removeDevice = "config/device_registry/remove"
    case linkedDevices = "config/device_registry/list_linked_devices"
    case deviceTriggers = "device_automation/trigger/list"
    case deviceConditions = "device_automation/condition/list"
    case deviceActions = "device_automation/action/list"
    /// Gives entities to voice assistants, or takes them back.
    case exposeEntity = "homeassistant/expose_entity"
    /// An integration's entries: one in full, its name and system options, disabling it, and its sub-entries.
    case configEntry = "config_entries/get_single"
    case updateConfigEntry = "config_entries/update"
    case disableConfigEntry = "config_entries/disable"
    case subentries = "config_entries/subentries/list"
    case updateSubentry = "config_entries/subentries/update"
    case deleteSubentry = "config_entries/subentries/delete"
    /// Which integrations hand out diagnostics, and a path of the server signed to download them.
    case diagnosticsHandlers = "diagnostics/list"
    case diagnosticsHandler = "diagnostics/get"
    case signPath = "auth/sign_path"
    /// What an integration says of itself, and which integrations log at which level.
    case manifest = "manifest/get"
    case logInfo = "logger/log_info"
    case setIntegrationLogLevel = "logger/integration_log_level"
    /// The application credentials, and the integrations that take them.
    case applicationCredentials = "application_credentials/list"
    case applicationCredentialsConfig = "application_credentials/config"
    case applicationCredentialsConfigEntry = "application_credentials/config_entry"
    case createApplicationCredential = "application_credentials/create"
    case deleteApplicationCredential = "application_credentials/delete"
    /// The helpers with a form of their own: each kind is listed, made, changed and deleted by its domain.
    case inputBooleans = "input_boolean/list"
    case createInputBoolean = "input_boolean/create"
    case updateInputBoolean = "input_boolean/update"
    case deleteInputBoolean = "input_boolean/delete"
    case inputButtons = "input_button/list"
    case createInputButton = "input_button/create"
    case updateInputButton = "input_button/update"
    case deleteInputButton = "input_button/delete"
    case inputTexts = "input_text/list"
    case createInputText = "input_text/create"
    case updateInputText = "input_text/update"
    case deleteInputText = "input_text/delete"
    case inputNumbers = "input_number/list"
    case createInputNumber = "input_number/create"
    case updateInputNumber = "input_number/update"
    case deleteInputNumber = "input_number/delete"
    case inputDatetimes = "input_datetime/list"
    case createInputDatetime = "input_datetime/create"
    case updateInputDatetime = "input_datetime/update"
    case deleteInputDatetime = "input_datetime/delete"
    case inputSelects = "input_select/list"
    case createInputSelect = "input_select/create"
    case updateInputSelect = "input_select/update"
    case deleteInputSelect = "input_select/delete"
    case counters = "counter/list"
    case createCounter = "counter/create"
    case updateCounter = "counter/update"
    case deleteCounter = "counter/delete"
    case timers = "timer/list"
    case createTimer = "timer/create"
    case updateTimer = "timer/update"
    case deleteTimer = "timer/delete"
    case schedules = "schedule/list"
    case createSchedule = "schedule/create"
    case updateSchedule = "schedule/update"
    case deleteSchedule = "schedule/delete"
    /// Deletes a picture that was uploaded for an area or a person.
    case deleteImage = "image/delete"
    /// The backups' pages: one backup, where backups are kept, the automatic backups' settings and
    /// changing them, a backup of what is chosen, deleting and restoring one, and whether a key
    /// decrypts one as it is downloaded.
    case backupDetails = "backup/details"
    case backupAgents = "backup/agents/info"
    case backupConfig = "backup/config/info"
    case updateBackupConfig = "backup/config/update"
    case generateChosenBackup = "backup/generate"
    case deleteBackup = "backup/delete"
    case restoreBackup = "backup/restore"
    case canDecryptBackupOnDownload = "backup/can_decrypt_on_download"
    /// Performs an action as the frontend's `hass.callService` does. The system's pages send three:
    /// the log cleared, the YAML reloaded, Home Assistant restarted.
    case callService = "call_service"
    /// What the server guesses of where it is: units, currency, country, time zone.
    case detectCoreConfiguration = "config/core/detect"
    /// What every integration says of itself.
    case manifests = "manifest/list"
    /// The integration each entity comes from.
    case entitySources = "entity/source"
    /// The preview features the integrations offer, turning one on or off, and what the Supervisor
    /// backs up before an update, and changing that.
    case labFeatures = "labs/list"
    case updateLabFeature = "labs/update"
    case supervisorUpdateConfig = "hassio/update/config/info"
    case setSupervisorUpdateConfig = "hassio/update/config/update"
    /// How the entity ids of new entities are made, changing it, and a text as an id would spell it.
    case entityRegistrySettings = "config/entity_registry/settings/get"
    case updateEntityRegistrySettings = "config/entity_registry/settings/update"
    case slugify
    /// Which AI task entities do what.
    case aiTaskPreferences = "ai_task/preferences/get"
    case setAITaskPreferences = "ai_task/preferences/set"
    /// The language model APIs an AI app can be given.
    case languageModelAPIs = "llm/api/list"
    /// Which network adapters the integrations use.
    case configureNetwork = "network/configure"
    /// Whether the user is logged in to Home Assistant Link and its remote connection is on.
    case cloudStatus = "cloud/status"
    /// The HTTP server's configurations, saving one as a trial and keeping the one on trial.
    case httpConfig = "http/config"
    case configureHTTP = "http/config/configure"
    case promoteHTTPConfig = "http/config/promote"
    /// The statistics tool's fixes: the recorder's repairs raised or withdrawn, a statistic's unit
    /// said to be another, statistics deleted, a sum adjusted.
    case updateStatisticsIssues = "recorder/update_statistics_issues"
    case updateStatisticsMetadata = "recorder/update_statistics_metadata"
    case clearStatistics = "recorder/clear_statistics"
    case adjustSumStatistics = "recorder/adjust_sum_statistics"

    // The dashboards' settings, their resources, the energy configuration and the profile's sheets.

    /// A dashboard of the users' made, changed (its title, icon and who sees it) or deleted.
    case createLovelaceDashboard = "lovelace/dashboards/create"
    case updateLovelaceDashboard = "lovelace/dashboards/update"
    case deleteLovelaceDashboard = "lovelace/dashboards/delete"
    /// A whole configuration stored for a dashboard, in place of the one it had.
    case saveDashboardConfiguration = "lovelace/config/save"
    /// What is stored for a dashboard, forgotten: it goes back to being generated.
    case deleteDashboardConfiguration = "lovelace/config/delete"
    /// How a built-in panel is listed.
    case updatePanel = "frontend/update_panel"
    /// What the frontend keeps for everyone under a key, saved.
    case setFrontendSystemData = "frontend/set_system_data"
    /// Whether the dashboards' resources are kept by the server or written in YAML.
    case lovelaceInfo = "lovelace/info"
    /// The resources the dashboards load, and one made, changed or deleted.
    case lovelaceResources = "lovelace/resources"
    case createLovelaceResource = "lovelace/resources/create"
    case updateLovelaceResource = "lovelace/resources/update"
    case deleteLovelaceResource = "lovelace/resources/delete"
    /// A step of setting up a multi-factor authentication module for the user.
    case setupMFA = "auth/setup_mfa"
    /// The energy sources, devices and fixed costs, saved.
    case saveEnergyPreferences = "energy/save_prefs"
    /// What is wrong with the energy configuration.
    case validateEnergy = "energy/validate"
    /// The automation, script and scene editors: what they check before saving, what a device offers them
    /// in full, the runs the server remembers, the blueprints, and the actions they perform themselves.
    case validateConfig = "validate_config"
    case testCondition = "test_condition"
    case deviceTriggerCapabilities = "device_automation/trigger/capabilities"
    case deviceConditionCapabilities = "device_automation/condition/capabilities"
    case deviceActionCapabilities = "device_automation/action/capabilities"
    case traces = "trace/list"
    case trace = "trace/get"
    case traceContexts = "trace/contexts"
    case blueprints = "blueprint/list"
    case importBlueprint = "blueprint/import"
    case saveBlueprint = "blueprint/save"
    case deleteBlueprint = "blueprint/delete"
    case substituteBlueprint = "blueprint/substitute"
    /// The voice assistants' pages: an Assist pipeline made, changed, deleted and preferred, what one can be
    /// made of, the devices that run them, the runs the server remembers, what new entities are exposed to,
    /// entities' entries in full, and whether Home Assistant Cloud is signed in (which assistants there are).
    case createAssistPipeline = "assist_pipeline/pipeline/create"
    case updateAssistPipeline = "assist_pipeline/pipeline/update"
    case deleteAssistPipeline = "assist_pipeline/pipeline/delete"
    case setPreferredAssistPipeline = "assist_pipeline/pipeline/set_preferred"
    case assistPipelineLanguages = "assist_pipeline/language/list"
    case assistDevices = "assist_pipeline/device/list"
    case assistPipelineRuns = "assist_pipeline/pipeline_debug/list"
    case assistPipelineRun = "assist_pipeline/pipeline_debug/get"
    case conversationAgents = "conversation/agent/list"
    case speechToTextEngines = "stt/engine/list"
    case textToSpeechEngines = "tts/engine/list"
    case textToSpeechVoices = "tts/engine/voices"
    case wakeWords = "wake_word/info"
    case exposesNewEntities = "homeassistant/expose_new_entities/get"
    case setExposesNewEntities = "homeassistant/expose_new_entities/set"
    case entityRegistryEntries = "config/entity_registry/get_entries"
    /// Home Assistant Cloud's pages: the subscription, what is switched on, the remote connection, the webhooks
    /// that go through Cloud, the voices it speaks with, forgetting what the server keeps of an account, and a
    /// new account that signs in on its own once its address is confirmed. Signing in is not a command: it is
    /// posted (`CloudAccountEndpoint`).
    case cloudSubscription = "cloud/subscription"
    case updateCloudPreferences = "cloud/update_prefs"
    case connectCloudRemote = "cloud/remote/connect"
    case disconnectCloudRemote = "cloud/remote/disconnect"
    case createCloudhook = "cloud/cloudhook/create"
    case deleteCloudhook = "cloud/cloudhook/delete"
    case removeCloudData = "cloud/remove_data"
    case cloudTextToSpeechInfo = "cloud/tts/info"
    case attemptCloudAutoLogin = "cloud/attempt_auto_login_now"
    case resendCloudAutoLoginConfirmation = "cloud/resend_auto_login_confirm"
    case cancelCloudAutoLogin = "cloud/cancel_auto_login"
    /// The webhooks the server listens on, which Cloud can give an address to.
    case webhooks = "webhook/list"

    /// The Marketplace: what it is and what it says of itself, its warning, its GitHub connection, the
    /// repositories it lists, and one of them with its versions, installed, uninstalled and read again.
    case marketplaceInfo = "marketplace/info"
    case marketplaceAcceptWarning = "marketplace/warning/accept"
    case marketplaceConnectGitHub = "marketplace/github/connect"
    case marketplaceRepositories = "marketplace/repositories/list"
    case marketplaceDetectRepository = "marketplace/repositories/detect"
    case marketplaceAddRepository = "marketplace/repositories/add"
    case marketplaceRemoveRepository = "marketplace/repositories/remove"
    case marketplaceDismissNew = "marketplace/repositories/clear_new"
    case marketplaceRepository = "marketplace/repository/info"
    case marketplaceReleases = "marketplace/repository/releases"
    case marketplaceInstall = "marketplace/repository/install"
    case marketplaceUninstall = "marketplace/repository/uninstall"
    case marketplacePreReleases = "marketplace/repository/beta"
    case marketplaceRefresh = "marketplace/repository/refresh"

    // The integrations' panels.

    /// The Zigbee panel (ZHA): its devices, their clusters and bindings, the groups, the integration's options,
    /// the network's settings and backups, its channel and its topology.
    case zhaDevices = "zha/devices"
    case zhaDevice = "zha/device"
    case zhaBindableDevices = "zha/devices/bindable"
    case zhaGroupableDevices = "zha/devices/groupable"
    case zhaBindDevices = "zha/devices/bind"
    case zhaUnbindDevices = "zha/devices/unbind"
    case zhaBindGroup = "zha/groups/bind"
    case zhaUnbindGroup = "zha/groups/unbind"
    case zhaClusters = "zha/devices/clusters"
    case zhaClusterAttributes = "zha/devices/clusters/attributes"
    case zhaClusterCommands = "zha/devices/clusters/commands"
    case zhaReadAttribute = "zha/devices/clusters/attributes/value"
    case zhaGroups = "zha/groups"
    case zhaGroup = "zha/group"
    case zhaAddGroup = "zha/group/add"
    case zhaRemoveGroups = "zha/group/remove"
    case zhaAddGroupMembers = "zha/group/members/add"
    case zhaRemoveGroupMembers = "zha/group/members/remove"
    case zhaConfiguration = "zha/configuration"
    case zhaUpdateConfiguration = "zha/configuration/update"
    case zhaNetworkSettings = "zha/network/settings"
    case zhaCreateNetworkBackup = "zha/network/backups/create"
    case zhaNetworkBackups = "zha/network/backups/list"
    case zhaRestoreNetworkBackup = "zha/network/backups/restore"
    case zhaChangeChannel = "zha/network/change_channel"
    case zhaRefreshTopology = "zha/topology/update"
    /// The Z-Wave panel: a network's and a node's status, the inclusion's steps, SmartStart's provisioning
    /// entries, a node's configuration parameters and values, the routes, the firmware updates' state, the
    /// controller's reset and the driver's log level.
    case zwaveNetworkStatus = "zwave_js/network_status"
    case zwaveNetworkNeighbors = "zwave_js/network_neighbors"
    case zwaveDataCollectionStatus = "zwave_js/data_collection_status"
    case zwaveUpdateDataCollectionPreference = "zwave_js/update_data_collection_preference"
    case zwaveProvisioningEntries = "zwave_js/get_provisioning_entries"
    case zwaveStopInclusion = "zwave_js/stop_inclusion"
    case zwaveStopExclusion = "zwave_js/stop_exclusion"
    case zwaveGrantSecurityClasses = "zwave_js/grant_security_classes"
    case zwaveTryParseDSK = "zwave_js/try_parse_dsk_from_qr_code_string"
    case zwaveValidateDSKAndEnterPIN = "zwave_js/validate_dsk_and_enter_pin"
    case zwaveSupportsFeature = "zwave_js/supports_feature"
    case zwaveParseQRCode = "zwave_js/parse_qr_code_string"
    case zwaveLookupDevice = "zwave_js/lookup_device"
    case zwaveProvisionSmartStartNode = "zwave_js/provision_smart_start_node"
    case zwaveUnprovisionSmartStartNode = "zwave_js/unprovision_smart_start_node"
    case zwaveNodeStatus = "zwave_js/node_status"
    case zwaveNodeCapabilities = "zwave_js/node_capabilities"
    case zwaveNodeMetadata = "zwave_js/node_metadata"
    case zwaveNodeAlerts = "zwave_js/node_alerts"
    case zwaveConfigParameters = "zwave_js/get_config_parameters"
    case zwaveSetConfigParameter = "zwave_js/set_config_parameter"
    case zwaveSetRawConfigParameter = "zwave_js/set_raw_config_parameter"
    case zwaveRawConfigParameter = "zwave_js/get_raw_config_parameter"
    case zwaveInvokeCCApi = "zwave_js/invoke_cc_api"
    case zwaveRefreshNodeValues = "zwave_js/refresh_node_values"
    case zwaveRefreshNodeCCValues = "zwave_js/refresh_node_cc_values"
    case zwaveRebuildNodeRoutes = "zwave_js/rebuild_node_routes"
    case zwaveBeginRebuildingRoutes = "zwave_js/begin_rebuilding_routes"
    case zwaveStopRebuildingRoutes = "zwave_js/stop_rebuilding_routes"
    case zwaveIsNodeFirmwareUpdateInProgress = "zwave_js/is_node_firmware_update_in_progress"
    case zwaveIsAnyOTAFirmwareUpdateInProgress = "zwave_js/is_any_ota_firmware_update_in_progress"
    case zwaveNodeFirmwareUpdateCapabilities = "zwave_js/get_node_firmware_update_capabilities"
    case zwaveAbortFirmwareUpdate = "zwave_js/abort_firmware_update"
    case zwaveHardResetController = "zwave_js/hard_reset_controller"
    case zwaveLogConfig = "zwave_js/get_log_config"
    case zwaveUpdateLogConfig = "zwave_js/update_log_config"
    case zwaveCancelSecureBootstrapS2 = "zwave_js/cancel_secure_bootstrap_s2"
    /// The Matter panel: the network's topology, a device commissioned, the Wi-Fi and Thread credentials new
    /// devices are given, a node's diagnostics, ping, commissioning window, fabrics and interview.
    case matterNetworkTopology = "matter/network_topology"
    case matterCommission = "matter/commission"
    case matterCommissionOnNetwork = "matter/commission_on_network"
    case matterSetWifiCredentials = "matter/set_wifi_credentials"
    case matterSetThread = "matter/set_thread"
    case matterNodeDiagnostics = "matter/node_diagnostics"
    case matterPingNode = "matter/ping_node"
    case matterOpenCommissioningWindow = "matter/open_commissioning_window"
    case matterRemoveFabric = "matter/remove_matter_fabric"
    case matterInterviewNode = "matter/interview_node"
    /// The Thread panel: the networks' credentials kept, added, forgotten and preferred, and the OpenThread
    /// border routers with their network and channel.
    case threadDatasets = "thread/list_datasets"
    case threadDatasetTLV = "thread/get_dataset_tlv"
    case threadAddDatasetTLV = "thread/add_dataset_tlv"
    case threadDeleteDataset = "thread/delete_dataset"
    case threadSetPreferredDataset = "thread/set_preferred_dataset"
    case threadSetPreferredBorderAgent = "thread/set_preferred_border_agent"
    case otbrInfo = "otbr/info"
    case otbrCreateNetwork = "otbr/create_network"
    case otbrSetNetwork = "otbr/set_network"
    case otbrSetChannel = "otbr/set_channel"
    /// The MQTT panel's debug information and explorer, the radio frequency transmitters, the Modbus
    /// connections and the serial ports.
    case mqttDeviceDebugInfo = "mqtt/device/debug_info"
    case mqttExplorerStructure = "mqtt/explorer/structure"
    case mqttExplorerDetails = "mqtt/explorer/details"
    case radioFrequencyList = "radio_frequency/list"
    case modbusConnections = "modbus/connections/list"
    case serialPorts = "usb/list_serial_ports"

    /// The commands that carry a password, a secret or a key: of what they send, only the
    /// command's name is ever logged.
    public static let unloggedCommands: Set<DashboardServerCommand> = [
        .changePassword, .createCredentials, .adminChangePassword, .createApplicationCredential,
        .updateBackupConfig, .generateChosenBackup, .restoreBackup, .canDecryptBackupOnDownload, .signPath,
        .supervisorAPI,
        .saveDashboardConfiguration, .setupMFA,
        .threadDatasetTLV, .threadAddDatasetTLV, .matterSetThread, .matterSetWifiCredentials, .matterCommission,
        .matterCommissionOnNetwork, .zwaveGrantSecurityClasses, .zwaveTryParseDSK, .zwaveValidateDSKAndEnterPIN,
        .zwaveParseQRCode, .zwaveProvisionSmartStartNode, .zwaveUnprovisionSmartStartNode, .zwaveInvokeCCApi,
        .zhaRestoreNetworkBackup,
    ]

    /// Whether the command changes something on the server, rather than only reading it.
    ///
    /// HAKit sends a request again when the connection comes back before its answer did. That is
    /// harmless for a read, but a change may already have been made: an event fired twice, a
    /// script run twice. A change is sent once, and fails with the connection instead.
    public var changesServer: Bool {
        switch self {
        case .updateEntityRegistryEntry, .removeEntityRegistryEntry, .ignoreRepairsIssue, .ignoreConfigFlow,
             .moveTodoItem, .createCalendarEvent, .updateCalendarEvent, .deleteCalendarEvent, .setFrontendUserData,
             .deleteRefreshToken, .deleteAllRefreshTokens, .setRefreshTokenExpiry, .createLongLivedAccessToken,
             .changePassword, .deposeMFA, .generateBackup, .setAnalyticsPreferences, .executeScript, .fireEvent,
             .updateCoreConfiguration, .updateOwnProfile,
             .createArea, .updateArea, .deleteArea, .reorderAreas, .createFloor, .updateFloor, .deleteFloor,
             .reorderFloors, .createLabel, .updateLabel, .deleteLabel, .createCategory, .updateCategory,
             .deleteCategory, .createTag, .updateTag, .deleteTag, .createPerson, .updatePerson, .deletePerson,
             .createZone, .updateZone, .deleteZone, .createUser, .updateUser, .deleteUser, .createCredentials,
             .adminChangePassword, .adminChangeUsername, .updateDevice, .removeDevice, .exposeEntity,
             .updateConfigEntry, .disableConfigEntry, .updateSubentry, .deleteSubentry, .setIntegrationLogLevel,
             .createApplicationCredential, .deleteApplicationCredential, .createInputBoolean, .updateInputBoolean,
             .deleteInputBoolean, .createInputButton, .updateInputButton, .deleteInputButton, .createInputText,
             .updateInputText, .deleteInputText, .createInputNumber, .updateInputNumber, .deleteInputNumber,
             .createInputDatetime, .updateInputDatetime, .deleteInputDatetime, .createInputSelect,
             .updateInputSelect, .deleteInputSelect, .createCounter, .updateCounter, .deleteCounter, .createTimer,
             .updateTimer, .deleteTimer, .createSchedule, .updateSchedule, .deleteSchedule, .deleteImage,
             .updateBackupConfig, .generateChosenBackup, .deleteBackup, .restoreBackup, .callService,
             .updateLabFeature, .setSupervisorUpdateConfig, .updateEntityRegistrySettings, .setAITaskPreferences,
             .configureNetwork,
             .configureHTTP, .promoteHTTPConfig, .updateStatisticsIssues, .updateStatisticsMetadata,
             .clearStatistics, .adjustSumStatistics,
             .createLovelaceDashboard, .updateLovelaceDashboard, .deleteLovelaceDashboard,
             .saveDashboardConfiguration, .deleteDashboardConfiguration, .updatePanel, .setFrontendSystemData,
             .createLovelaceResource,
             .updateLovelaceResource, .deleteLovelaceResource, .setupMFA, .saveEnergyPreferences:
            return true
        case .dashboardConfiguration, .areaRegistry, .floorRegistry, .deviceRegistry, .entityRegistry,
             .serverConfiguration, .currentUser, .panels, .icons, .energyPreferences, .energyInfo, .themes,
             .commonControls, .frontendSystemData, .repairs, .history, .sensorConvertibleUnits,
             .numberConvertibleUnits, .automaticEntityIds, .scriptConfiguration, .ingressInfo, .ingressSession,
             .ingressValidateSession, .supervisorAPI, .statisticsMetadata, .statistics, .statisticDuringPeriod,
             .logbook, .states, .frontendUserData, .translations, .related, .entityRegistryEntry,
             .browseMediaPlayer, .browseMediaSource, .resolveMediaSource, .lovelaceDashboards, .refreshTokens,
             .fullEntityRegistry, .configEntries, .labelRegistry, .categoryRegistry, .tags, .persons, .zones, .users,
             .automationConfiguration, .systemLog, .network, .networkURLs, .hardwareInfo, .databaseUsage,
             .backupInfo, .analytics, .assistPipelines, .exposedEntities, .services, .statisticIds,
             .validateStatistics, .debugConversation, .integrationDescriptions, .integrationSetupInfo,
             .linkedDevices, .deviceTriggers, .deviceConditions, .deviceActions, .configEntry, .subentries,
             .diagnosticsHandlers, .diagnosticsHandler, .signPath, .manifest, .logInfo, .applicationCredentials,
             .applicationCredentialsConfig, .applicationCredentialsConfigEntry, .inputBooleans, .inputButtons,
             .inputTexts, .inputNumbers, .inputDatetimes, .inputSelects, .counters, .timers, .schedules,
             .backupDetails, .backupAgents, .backupConfig, .canDecryptBackupOnDownload, .detectCoreConfiguration,
             .manifests, .labFeatures, .supervisorUpdateConfig, .entityRegistrySettings, .slugify,
             .aiTaskPreferences, .languageModelAPIs, .entitySources, .cloudStatus, .httpConfig,
             .lovelaceInfo, .lovelaceResources, .validateEnergy:
            return false
        // The automation, script and scene editors, the traces and the blueprints.
        case .saveBlueprint, .deleteBlueprint:
            return true
        case .validateConfig, .testCondition, .deviceTriggerCapabilities, .deviceConditionCapabilities,
             .deviceActionCapabilities, .traces, .trace, .traceContexts, .blueprints, .importBlueprint,
             .substituteBlueprint:
            return false
        // The voice assistants' pages.
        case .createAssistPipeline, .updateAssistPipeline, .deleteAssistPipeline, .setPreferredAssistPipeline,
             .setExposesNewEntities:
            return true
        // Home Assistant Cloud's pages.
        case .updateCloudPreferences, .connectCloudRemote, .disconnectCloudRemote, .createCloudhook,
             .deleteCloudhook, .removeCloudData, .attemptCloudAutoLogin, .resendCloudAutoLoginConfirmation,
             .cancelCloudAutoLogin:
            return true
        case .cloudSubscription, .cloudTextToSpeechInfo, .webhooks:
            return false
        case .assistPipelineLanguages, .assistDevices, .assistPipelineRuns, .assistPipelineRun, .conversationAgents,
             .speechToTextEngines, .textToSpeechEngines, .textToSpeechVoices, .wakeWords, .exposesNewEntities,
             .entityRegistryEntries:
            return false
        // The integrations' panels, as the kit says of each request whether it changes anything.
        case .zhaBindDevices, .zhaUnbindDevices, .zhaBindGroup, .zhaUnbindGroup, .zhaAddGroup, .zhaRemoveGroups,
             .zhaAddGroupMembers, .zhaRemoveGroupMembers, .zhaUpdateConfiguration, .zhaRestoreNetworkBackup,
             .zhaChangeChannel, .zhaRefreshTopology, .zwaveNetworkNeighbors, .zwaveUpdateDataCollectionPreference,
             .zwaveStopInclusion, .zwaveStopExclusion, .zwaveGrantSecurityClasses, .zwaveValidateDSKAndEnterPIN,
             .zwaveProvisionSmartStartNode, .zwaveUnprovisionSmartStartNode, .zwaveSetConfigParameter,
             .zwaveSetRawConfigParameter, .zwaveInvokeCCApi, .zwaveRefreshNodeValues, .zwaveRefreshNodeCCValues,
             .zwaveRebuildNodeRoutes, .zwaveBeginRebuildingRoutes, .zwaveStopRebuildingRoutes,
             .zwaveAbortFirmwareUpdate, .zwaveHardResetController, .zwaveUpdateLogConfig,
             .zwaveCancelSecureBootstrapS2, .matterCommission, .matterCommissionOnNetwork, .matterSetWifiCredentials,
             .matterSetThread, .matterOpenCommissioningWindow, .matterRemoveFabric, .matterInterviewNode,
             .threadAddDatasetTLV, .threadDeleteDataset, .threadSetPreferredDataset, .threadSetPreferredBorderAgent,
             .otbrCreateNetwork, .otbrSetNetwork, .otbrSetChannel, .marketplaceAcceptWarning,
             .marketplaceConnectGitHub, .marketplaceAddRepository, .marketplaceRemoveRepository,
             .marketplaceDismissNew, .marketplaceInstall, .marketplaceUninstall, .marketplacePreReleases,
             .marketplaceRefresh:
            return true
        case .zhaDevices, .zhaDevice, .zhaBindableDevices, .zhaGroupableDevices, .zhaClusters, .zhaClusterAttributes,
             .zhaClusterCommands, .zhaReadAttribute, .zhaGroups, .zhaGroup, .zhaConfiguration, .zhaNetworkSettings,
             .zhaCreateNetworkBackup, .zhaNetworkBackups, .zwaveNetworkStatus, .zwaveDataCollectionStatus,
             .zwaveProvisioningEntries, .zwaveTryParseDSK, .zwaveSupportsFeature, .zwaveParseQRCode,
             .zwaveLookupDevice, .zwaveNodeStatus, .zwaveNodeCapabilities, .zwaveNodeMetadata, .zwaveNodeAlerts,
             .zwaveConfigParameters, .zwaveRawConfigParameter, .zwaveIsNodeFirmwareUpdateInProgress,
             .zwaveIsAnyOTAFirmwareUpdateInProgress, .zwaveNodeFirmwareUpdateCapabilities, .zwaveLogConfig,
             .matterNetworkTopology, .matterNodeDiagnostics, .matterPingNode, .threadDatasets, .threadDatasetTLV,
             .otbrInfo, .mqttDeviceDebugInfo, .mqttExplorerStructure, .mqttExplorerDetails, .radioFrequencyList,
             .modbusConnections, .serialPorts, .marketplaceInfo, .marketplaceRepositories,
             .marketplaceDetectRepository, .marketplaceRepository, .marketplaceReleases:
            return false
        }
    }

    /// Whether the command changes something when it is sent with these fields: the Supervisor's
    /// API reads with `get` and changes with anything else (a reboot, a new hostname), which is
    /// not sent a second time either.
    public func changesServer(fields: [String: Any]) -> Bool {
        if self == .supervisorAPI {
            return (fields["method"] as? String).map { $0.lowercased() != "get" } ?? false
        }
        return changesServer
    }
}
