@testable import HomeAssistant
@testable import Shared
import Testing

/// The names the dashboards use with a server are the server's own: a renamed case must not
/// change what is sent.
struct NativeHomeVocabularyTests {
    @Test func frontendUserDataAndTranslationsAreNamedAsTheServerNamesThem() {
        #expect(FrontendUserDataKey.allCases.map(\.rawValue) == ["language", "theme", "core"])
        #expect(FrontendTranslationCategory.allCases.map(\.rawValue) == [
            "entity", "entity_component", "title", "issues", "config", "options", "config_subentries", "selector",
            "services", "triggers", "conditions", "device_automation", "application_credentials", "mfa_setup",
            "config_panel", "integration_category", "integration_connectivity",
        ])
        #expect(FrontendTranslationCategory.dashboardWording == [.entity, .entityComponent, .title])
    }

    @Test(arguments: [
        (DashboardServerCommand.dashboardConfiguration, "lovelace/config"),
        (.areaRegistry, "config/area_registry/list"),
        (.floorRegistry, "config/floor_registry/list"),
        (.deviceRegistry, "config/device_registry/list"),
        (.entityRegistry, "config/entity_registry/list_for_display"),
        (.serverConfiguration, "get_config"),
        (.currentUser, "auth/current_user"),
        (.panels, "get_panels"),
        (.icons, "frontend/get_icons"),
        (.energyPreferences, "energy/get_prefs"),
        (.commonControls, "usage_prediction/common_control"),
        (.frontendSystemData, "frontend/get_system_data"),
        (.repairs, "repairs/list_issues"),
        (.history, "history/history_during_period"),
        (.logbook, "logbook/get_events"),
        (.states, "get_states"),
        (.frontendUserData, "frontend/get_user_data"),
        (.translations, "frontend/get_translations"),
        (.related, "search/related"),
        (.scriptConfiguration, "script/config"),
        (.ingressInfo, "supervisor/ingress/info"),
        (.ingressSession, "supervisor/ingress/session"),
        (.ingressValidateSession, "supervisor/ingress/validate_session"),
        (.supervisorAPI, "supervisor/api"),
        (.entityRegistryEntry, "config/entity_registry/get"),
        (.updateEntityRegistryEntry, "config/entity_registry/update"),
        (.removeEntityRegistryEntry, "config/entity_registry/remove"),
        (.fullEntityRegistry, "config/entity_registry/list"),
        (.configEntries, "config_entries/get"),
        (.labelRegistry, "config/label_registry/list"),
        (.categoryRegistry, "config/category_registry/list"),
        (.tags, "tag/list"),
        (.persons, "person/list"),
        (.zones, "zone/list"),
        (.users, "config/auth/list"),
        (.automationConfiguration, "automation/config"),
        (.statisticDuringPeriod, "recorder/statistic_during_period"),
        (.systemLog, "system_log/list"),
        (.network, "network"),
        (.networkURLs, "network/url"),
        (.hardwareInfo, "hardware/info"),
        (.databaseUsage, "recorder/database_usage"),
        (.backupInfo, "backup/info"),
        (.generateBackup, "backup/generate_with_automatic_settings"),
        (.analytics, "analytics"),
        (.setAnalyticsPreferences, "analytics/preferences"),
        (.assistPipelines, "assist_pipeline/pipeline/list"),
        (.exposedEntities, "homeassistant/expose_entity/list"),
        (.services, "get_services"),
        (.executeScript, "execute_script"),
        (.statisticIds, "recorder/list_statistic_ids"),
        (.validateStatistics, "recorder/validate_statistics"),
        (.fireEvent, "fire_event"),
        (.debugConversation, "conversation/agent/homeassistant/debug"),
        (.updateCoreConfiguration, "config/core/update"),
        (.integrationDescriptions, "integration/descriptions"),
        (.integrationSetupInfo, "integration/setup_info"),
    ])
    func aCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    /// The registries' editors and the device, entity, helper and integration pages.
    private static let registriesCommandNames: [(DashboardServerCommand, String)] = [
        (.createArea, "config/area_registry/create"),
        (.updateArea, "config/area_registry/update"),
        (.deleteArea, "config/area_registry/delete"),
        (.reorderAreas, "config/area_registry/reorder"),
        (.createFloor, "config/floor_registry/create"),
        (.updateFloor, "config/floor_registry/update"),
        (.deleteFloor, "config/floor_registry/delete"),
        (.reorderFloors, "config/floor_registry/reorder"),
        (.createLabel, "config/label_registry/create"),
        (.updateLabel, "config/label_registry/update"),
        (.deleteLabel, "config/label_registry/delete"),
        (.createCategory, "config/category_registry/create"),
        (.updateCategory, "config/category_registry/update"),
        (.deleteCategory, "config/category_registry/delete"),
        (.createTag, "tag/create"),
        (.updateTag, "tag/update"),
        (.deleteTag, "tag/delete"),
        (.createPerson, "person/create"),
        (.updatePerson, "person/update"),
        (.deletePerson, "person/delete"),
        (.createZone, "zone/create"),
        (.updateZone, "zone/update"),
        (.deleteZone, "zone/delete"),
        (.createUser, "config/auth/create"),
        (.updateUser, "config/auth/update"),
        (.deleteUser, "config/auth/delete"),
        (.createCredentials, "config/auth_provider/homeassistant/create"),
        (.adminChangePassword, "config/auth_provider/homeassistant/admin_change_password"),
        (.adminChangeUsername, "config/auth_provider/homeassistant/admin_change_username"),
        (.updateDevice, "config/device_registry/update"),
        (.removeDevice, "config/device_registry/remove"),
        (.linkedDevices, "config/device_registry/list_linked_devices"),
        (.deviceTriggers, "device_automation/trigger/list"),
        (.deviceConditions, "device_automation/condition/list"),
        (.deviceActions, "device_automation/action/list"),
        (.exposeEntity, "homeassistant/expose_entity"),
        (.configEntry, "config_entries/get_single"),
        (.updateConfigEntry, "config_entries/update"),
        (.disableConfigEntry, "config_entries/disable"),
        (.subentries, "config_entries/subentries/list"),
        (.updateSubentry, "config_entries/subentries/update"),
        (.deleteSubentry, "config_entries/subentries/delete"),
        (.diagnosticsHandlers, "diagnostics/list"),
        (.diagnosticsHandler, "diagnostics/get"),
        (.signPath, "auth/sign_path"),
        (.manifest, "manifest/get"),
        (.logInfo, "logger/log_info"),
        (.setIntegrationLogLevel, "logger/integration_log_level"),
        (.applicationCredentials, "application_credentials/list"),
        (.applicationCredentialsConfig, "application_credentials/config"),
        (.applicationCredentialsConfigEntry, "application_credentials/config_entry"),
        (.createApplicationCredential, "application_credentials/create"),
        (.deleteApplicationCredential, "application_credentials/delete"),
        (.inputBooleans, "input_boolean/list"),
        (.createInputBoolean, "input_boolean/create"),
        (.updateInputBoolean, "input_boolean/update"),
        (.deleteInputBoolean, "input_boolean/delete"),
        (.inputButtons, "input_button/list"),
        (.createInputButton, "input_button/create"),
        (.updateInputButton, "input_button/update"),
        (.deleteInputButton, "input_button/delete"),
        (.inputTexts, "input_text/list"),
        (.createInputText, "input_text/create"),
        (.updateInputText, "input_text/update"),
        (.deleteInputText, "input_text/delete"),
        (.inputNumbers, "input_number/list"),
        (.createInputNumber, "input_number/create"),
        (.updateInputNumber, "input_number/update"),
        (.deleteInputNumber, "input_number/delete"),
        (.inputDatetimes, "input_datetime/list"),
        (.createInputDatetime, "input_datetime/create"),
        (.updateInputDatetime, "input_datetime/update"),
        (.deleteInputDatetime, "input_datetime/delete"),
        (.inputSelects, "input_select/list"),
        (.createInputSelect, "input_select/create"),
        (.updateInputSelect, "input_select/update"),
        (.deleteInputSelect, "input_select/delete"),
        (.counters, "counter/list"),
        (.createCounter, "counter/create"),
        (.updateCounter, "counter/update"),
        (.deleteCounter, "counter/delete"),
        (.timers, "timer/list"),
        (.createTimer, "timer/create"),
        (.updateTimer, "timer/update"),
        (.deleteTimer, "timer/delete"),
        (.schedules, "schedule/list"),
        (.createSchedule, "schedule/create"),
        (.updateSchedule, "schedule/update"),
        (.deleteSchedule, "schedule/delete"),
        (.deleteImage, "image/delete"),
    ]

    @Test(arguments: registriesCommandNames)
    func aRegistriesCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func everyRegistriesCommandIsNamed() {
        #expect(Self.registriesCommandNames.count == 90)
        #expect(Set(Self.registriesCommandNames.map(\.0)).count == 90)
    }

    /// The automation, script and scene editors, the traces and the blueprints.
    private static let automationsCommandNames: [(DashboardServerCommand, String)] = [
        (.validateConfig, "validate_config"),
        (.testCondition, "test_condition"),
        (.deviceTriggerCapabilities, "device_automation/trigger/capabilities"),
        (.deviceConditionCapabilities, "device_automation/condition/capabilities"),
        (.deviceActionCapabilities, "device_automation/action/capabilities"),
        (.traces, "trace/list"),
        (.trace, "trace/get"),
        (.traceContexts, "trace/contexts"),
        (.blueprints, "blueprint/list"),
        (.importBlueprint, "blueprint/import"),
        (.saveBlueprint, "blueprint/save"),
        (.deleteBlueprint, "blueprint/delete"),
        (.substituteBlueprint, "blueprint/substitute"),
        (.callService, "call_service"),
    ]

    @Test(arguments: automationsCommandNames)
    func anAutomationsCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func everyAutomationsCommandIsNamed() {
        #expect(Self.automationsCommandNames.count == 14)
        #expect(Set(Self.automationsCommandNames.map(\.0)).count == 14)
        // The editors also read with what the lists and a device's page already did, and run
        // actions as the developer tools do.
        #expect(AutomationsAppIntent.commands == Set(Self.automationsCommandNames.map(\.0)).union([
            .automationConfiguration, .scriptConfiguration, .deviceTriggers, .deviceConditions, .deviceActions,
            .executeScript,
        ]))
    }

    /// The voice assistants' pages.
    private static let voiceCommandNames: [(DashboardServerCommand, String)] = [
        (.createAssistPipeline, "assist_pipeline/pipeline/create"),
        (.updateAssistPipeline, "assist_pipeline/pipeline/update"),
        (.deleteAssistPipeline, "assist_pipeline/pipeline/delete"),
        (.setPreferredAssistPipeline, "assist_pipeline/pipeline/set_preferred"),
        (.assistPipelineLanguages, "assist_pipeline/language/list"),
        (.assistDevices, "assist_pipeline/device/list"),
        (.assistPipelineRuns, "assist_pipeline/pipeline_debug/list"),
        (.assistPipelineRun, "assist_pipeline/pipeline_debug/get"),
        (.conversationAgents, "conversation/agent/list"),
        (.speechToTextEngines, "stt/engine/list"),
        (.textToSpeechEngines, "tts/engine/list"),
        (.textToSpeechVoices, "tts/engine/voices"),
        (.wakeWords, "wake_word/info"),
        (.exposesNewEntities, "homeassistant/expose_new_entities/get"),
        (.setExposesNewEntities, "homeassistant/expose_new_entities/set"),
        (.entityRegistryEntries, "config/entity_registry/get_entries"),
        (.cloudStatus, "cloud/status"),
        (.cloudSubscription, "cloud/subscription"),
        (.updateCloudPreferences, "cloud/update_prefs"),
        (.connectCloudRemote, "cloud/remote/connect"),
        (.disconnectCloudRemote, "cloud/remote/disconnect"),
        (.createCloudhook, "cloud/cloudhook/create"),
        (.deleteCloudhook, "cloud/cloudhook/delete"),
        (.removeCloudData, "cloud/remove_data"),
        (.cloudTextToSpeechInfo, "cloud/tts/info"),
        (.attemptCloudAutoLogin, "cloud/attempt_auto_login_now"),
        (.resendCloudAutoLoginConfirmation, "cloud/resend_auto_login_confirm"),
        (.cancelCloudAutoLogin, "cloud/cancel_auto_login"),
        (.webhooks, "webhook/list"),
    ]

    @Test(arguments: voiceCommandNames)
    func aVoiceCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func everyVoiceCommandIsNamed() {
        #expect(Self.voiceCommandNames.count == 29)
        #expect(Set(Self.voiceCommandNames.map(\.0)).count == 29)
        // The pages also read the pipelines and what is exposed as the older page did, and expose
        // entities as an entity's own page does.
        #expect(VoiceAppIntent.commands == Set(Self.voiceCommandNames.map(\.0)).union([
            .assistPipelines, .exposedEntities, .exposeEntity,
        ]))
    }

    @Test func everyCommandIsCovered() {
        #expect(DashboardServerCommand.allCases.count == 363)
        #expect(Set(DashboardServerCommand.allCases.map(\.rawValue)).count == 363)
        #expect(DashboardServerCommand.setFrontendUserData.rawValue == "frontend/set_user_data")
        #expect(DashboardServerCommand.lovelaceDashboards.rawValue == "lovelace/dashboards/list")
        #expect(DashboardServerCommand.refreshTokens.rawValue == "auth/refresh_tokens")
        #expect(DashboardServerCommand.deleteRefreshToken.rawValue == "auth/delete_refresh_token")
        #expect(DashboardServerCommand.deleteAllRefreshTokens.rawValue == "auth/delete_all_refresh_tokens")
        #expect(DashboardServerCommand.setRefreshTokenExpiry.rawValue == "auth/refresh_token_set_expiry")
        #expect(DashboardServerCommand.createLongLivedAccessToken.rawValue == "auth/long_lived_access_token")
        #expect(DashboardServerCommand.changePassword.rawValue == "config/auth_provider/homeassistant/change_password")
        #expect(DashboardServerCommand.deposeMFA.rawValue == "auth/depose_mfa")
        #expect(DashboardServerCommand.updateOwnProfile.rawValue == "person/update_own_profile")
        #expect(DashboardServerCommand.browseMediaPlayer.rawValue == "media_player/browse_media")
        #expect(DashboardServerCommand.browseMediaSource.rawValue == "media_source/browse_media")
        #expect(DashboardServerCommand.resolveMediaSource.rawValue == "media_source/resolve_media")
        #expect(DashboardServerCommand.ignoreRepairsIssue.rawValue == "repairs/ignore_issue")
        #expect(DashboardServerCommand.ignoreConfigFlow.rawValue == "config_entries/ignore_flow")
        #expect(DashboardServerCommand.moveTodoItem.rawValue == "todo/item/move")
    }

    @Test func theCommandsThatChangeTheServerAreKnown() {
        #expect(Set(DashboardServerCommand.allCases.filter(\.changesServer)) == [
            .updateEntityRegistryEntry, .removeEntityRegistryEntry, .ignoreRepairsIssue, .ignoreConfigFlow,
            .moveTodoItem, .createCalendarEvent, .updateCalendarEvent, .deleteCalendarEvent, .setFrontendUserData,
            .deleteRefreshToken, .deleteAllRefreshTokens, .setRefreshTokenExpiry, .createLongLivedAccessToken,
            .changePassword, .deposeMFA, .generateBackup, .setAnalyticsPreferences, .executeScript, .fireEvent,
            .updateCoreConfiguration, .updateOwnProfile,
            // What the Marketplace's pages change.
            .marketplaceAcceptWarning, .marketplaceConnectGitHub, .marketplaceAddRepository,
            .marketplaceRemoveRepository, .marketplaceDismissNew, .marketplaceInstall, .marketplaceUninstall,
            .marketplacePreReleases, .marketplaceRefresh,
            // What the registries' pages change.
            .createArea, .updateArea, .deleteArea, .reorderAreas, .createFloor, .updateFloor, .deleteFloor,
            .reorderFloors, .createLabel, .updateLabel, .deleteLabel, .createCategory, .updateCategory,
            .deleteCategory, .createTag, .updateTag, .deleteTag, .createPerson, .updatePerson, .deletePerson,
            .createZone, .updateZone, .deleteZone, .createUser, .updateUser, .deleteUser, .createCredentials,
            .adminChangePassword, .adminChangeUsername, .updateDevice, .removeDevice, .exposeEntity,
            .updateConfigEntry, .disableConfigEntry, .updateSubentry, .deleteSubentry, .setIntegrationLogLevel,
            .createApplicationCredential, .deleteApplicationCredential, .createInputBoolean, .updateInputBoolean,
            .deleteInputBoolean, .createInputButton, .updateInputButton, .deleteInputButton, .createInputText,
            .updateInputText, .deleteInputText, .createInputNumber, .updateInputNumber, .deleteInputNumber,
            .createInputDatetime, .updateInputDatetime, .deleteInputDatetime, .createInputSelect, .updateInputSelect,
            .deleteInputSelect, .createCounter, .updateCounter, .deleteCounter, .createTimer, .updateTimer,
            .deleteTimer, .createSchedule, .updateSchedule, .deleteSchedule, .deleteImage,
            // What the system's pages change.
            .updateBackupConfig, .generateChosenBackup, .deleteBackup, .restoreBackup, .callService,
            .updateLabFeature, .setSupervisorUpdateConfig, .updateEntityRegistrySettings, .setAITaskPreferences,
            .configureNetwork, .configureHTTP, .promoteHTTPConfig, .updateStatisticsIssues, .updateStatisticsMetadata,
            .clearStatistics, .adjustSumStatistics,
            // What the dashboards' pages change.
            .createLovelaceDashboard, .updateLovelaceDashboard, .deleteLovelaceDashboard,
            .saveDashboardConfiguration, .deleteDashboardConfiguration, .updatePanel, .setFrontendSystemData,
            .createLovelaceResource, .updateLovelaceResource, .deleteLovelaceResource, .setupMFA,
            .saveEnergyPreferences,
            // What the automations' editors and the blueprints change (and `callService`, above).
            .saveBlueprint, .deleteBlueprint,
            // What the voice assistants' pages change.
            .createAssistPipeline, .updateAssistPipeline, .deleteAssistPipeline, .setPreferredAssistPipeline,
            .setExposesNewEntities,
            // What Home Assistant Cloud's pages change.
            .updateCloudPreferences, .connectCloudRemote, .disconnectCloudRemote, .createCloudhook,
            .deleteCloudhook, .removeCloudData, .attemptCloudAutoLogin, .resendCloudAutoLoginConfirmation,
            .cancelCloudAutoLogin,
            // What the integrations' panels change: Zigbee, Z-Wave, Matter, Thread and its border routers.
            .zhaBindDevices, .zhaUnbindDevices, .zhaBindGroup, .zhaUnbindGroup, .zhaAddGroup, .zhaRemoveGroups,
            .zhaAddGroupMembers, .zhaRemoveGroupMembers, .zhaUpdateConfiguration, .zhaRestoreNetworkBackup,
            .zhaChangeChannel, .zhaRefreshTopology,
            .zwaveNetworkNeighbors, .zwaveUpdateDataCollectionPreference, .zwaveStopInclusion, .zwaveStopExclusion,
            .zwaveGrantSecurityClasses, .zwaveValidateDSKAndEnterPIN, .zwaveProvisionSmartStartNode,
            .zwaveUnprovisionSmartStartNode, .zwaveSetConfigParameter, .zwaveSetRawConfigParameter,
            .zwaveInvokeCCApi, .zwaveRefreshNodeValues, .zwaveRefreshNodeCCValues, .zwaveRebuildNodeRoutes,
            .zwaveBeginRebuildingRoutes, .zwaveStopRebuildingRoutes, .zwaveAbortFirmwareUpdate,
            .zwaveHardResetController, .zwaveUpdateLogConfig, .zwaveCancelSecureBootstrapS2,
            .matterCommission, .matterCommissionOnNetwork, .matterSetWifiCredentials, .matterSetThread,
            .matterOpenCommissioningWindow, .matterRemoveFabric, .matterInterviewNode,
            .threadAddDatasetTLV, .threadDeleteDataset, .threadSetPreferredDataset, .threadSetPreferredBorderAgent,
            .otbrCreateNetwork, .otbrSetNetwork, .otbrSetChannel,
        ])
    }

    @Test(arguments: [
        (DashboardServerCommand.createLovelaceDashboard, "lovelace/dashboards/create"),
        (.updateLovelaceDashboard, "lovelace/dashboards/update"),
        (.deleteLovelaceDashboard, "lovelace/dashboards/delete"),
        (.saveDashboardConfiguration, "lovelace/config/save"),
        (.deleteDashboardConfiguration, "lovelace/config/delete"),
        (.updatePanel, "frontend/update_panel"),
        (.setFrontendSystemData, "frontend/set_system_data"),
        (.lovelaceInfo, "lovelace/info"),
        (.lovelaceResources, "lovelace/resources"),
        (.createLovelaceResource, "lovelace/resources/create"),
        (.updateLovelaceResource, "lovelace/resources/update"),
        (.deleteLovelaceResource, "lovelace/resources/delete"),
        (.setupMFA, "auth/setup_mfa"),
        (.saveEnergyPreferences, "energy/save_prefs"),
        (.validateEnergy, "energy/validate"),
    ])
    func aDashboardsCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test(arguments: [
        (DashboardServerCommand.backupDetails, "backup/details"),
        (.backupAgents, "backup/agents/info"),
        (.backupConfig, "backup/config/info"),
        (.updateBackupConfig, "backup/config/update"),
        (.generateChosenBackup, "backup/generate"),
        (.deleteBackup, "backup/delete"),
        (.restoreBackup, "backup/restore"),
        (.canDecryptBackupOnDownload, "backup/can_decrypt_on_download"),
        (.callService, "call_service"),
        (.detectCoreConfiguration, "config/core/detect"),
        (.manifests, "manifest/list"),
        (.labFeatures, "labs/list"),
        (.updateLabFeature, "labs/update"),
        (.entitySources, "entity/source"),
        (.supervisorUpdateConfig, "hassio/update/config/info"),
        (.setSupervisorUpdateConfig, "hassio/update/config/update"),
        (.entityRegistrySettings, "config/entity_registry/settings/get"),
        (.updateEntityRegistrySettings, "config/entity_registry/settings/update"),
        (.slugify, "slugify"),
        (.aiTaskPreferences, "ai_task/preferences/get"),
        (.setAITaskPreferences, "ai_task/preferences/set"),
        (.languageModelAPIs, "llm/api/list"),
        (.configureNetwork, "network/configure"),
        (.cloudStatus, "cloud/status"),
        (.httpConfig, "http/config"),
        (.configureHTTP, "http/config/configure"),
        (.promoteHTTPConfig, "http/config/promote"),
        (.updateStatisticsIssues, "recorder/update_statistics_issues"),
        (.updateStatisticsMetadata, "recorder/update_statistics_metadata"),
        (.clearStatistics, "recorder/clear_statistics"),
        (.adjustSumStatistics, "recorder/adjust_sum_statistics"),
    ])
    func aSystemPagesCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func theSettingsPagesOnlyReadWhatTheirListsShow() {
        #expect(ConfigPanelAppIntent.commands == [
            .areaRegistry, .floorRegistry, .deviceRegistry, .fullEntityRegistry, .configEntries, .labelRegistry,
            .categoryRegistry, .tags, .persons, .zones, .users, .related, .automationConfiguration,
            .scriptConfiguration, .integrationDescriptions,
        ])
    }

    @Test func theStatisticsCardsOnlyReadTheRecorder() {
        #expect(RecorderStatisticsAppIntent.commands == [.statistics, .statisticDuringPeriod, .statisticsMetadata])
    }

    @Test func serverComponentsAreNamedAsTheServerListsThem() {
        #expect(ServerComponent.allCases.map(\.rawValue) == ["energy", "usage_prediction", "conversation"])
    }

    @Test func subscriptionsAreNamedAsTheServerNamesThem() {
        #expect(Set(DashboardServerSubscription.allCases.map(\.rawValue)) == [
            "frontend/subscribe_system_data", "frontend/subscribe_user_data", "config_entries/flow/subscribe",
            "weather/subscribe_forecast",
            "persistent_notification/subscribe", "todo/item/subscribe", "calendar/event/subscribe",
            "render_template", "timer_list/item/subscribe", "subscribe_events", "subscribe_bootstrap_progress",
            // What the system's pages follow.
            "backup/subscribe_events", "system_log/subscribe_raw", "system_health/info",
            "hardware/subscribe_system_status", "dhcp/subscribe_discovery", "ssdp/subscribe_discovery",
            "zeroconf/subscribe_discovery",
            // What the automations' editors follow.
            "trigger_platforms/subscribe", "condition_platforms/subscribe", "subscribe_trigger",
            "subscribe_condition",
            // What the voice assistants' pages run.
            "assist_pipeline/run",
            // What Home Assistant Cloud's pages follow.
            "cloud/subscribe_events",
            // What the integrations' panels start and follow.
            "zha/devices/permit", "zha/devices/reconfigure", "zwave_js/add_node", "zwave_js/remove_node",
            "zwave_js/remove_failed_node", "zwave_js/refresh_node_info", "zwave_js/backup_nvm",
            "zwave_js/restore_nvm", "zwave_js/subscribe_new_devices", "zwave_js/subscribe_node_status",
            "zwave_js/subscribe_config_parameter_updates", "zwave_js/subscribe_rebuild_routes_progress",
            "zwave_js/subscribe_controller_statistics", "zwave_js/subscribe_node_statistics",
            "zwave_js/subscribe_s2_inclusion", "zwave_js/subscribe_firmware_update_status",
            "zwave_js/subscribe_log_updates", "matter/subscribe_network_topology", "thread/discover_routers",
            "bluetooth/subscribe_advertisements", "bluetooth/subscribe_scanner_details",
            "bluetooth/subscribe_connection_allocations", "bluetooth/subscribe_scanner_state", "mqtt/subscribe",
            "lorawan/devices/subscribe",
            // What the Apps pages follow.
            "supervisor/subscribe",
            // What the Marketplace's pages follow.
            "marketplace/subscribe", "config_entries/subscribe",
        ])
    }
}
