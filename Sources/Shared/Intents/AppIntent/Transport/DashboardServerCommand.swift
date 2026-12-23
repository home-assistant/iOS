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
             .updateCoreConfiguration, .updateOwnProfile:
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
             .validateStatistics, .debugConversation, .integrationSetupInfo:
            return false
        }
    }
}
