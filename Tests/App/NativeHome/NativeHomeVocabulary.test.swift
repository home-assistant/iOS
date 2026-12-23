@testable import HomeAssistant
@testable import Shared
import Testing

/// The names the dashboards use with a server are the server's own: a renamed case must not
/// change what is sent.
struct NativeHomeVocabularyTests {
    @Test func frontendUserDataAndTranslationsAreNamedAsTheServerNamesThem() {
        #expect(FrontendUserDataKey.allCases.map(\.rawValue) == ["language", "theme", "core"])
        #expect(FrontendTranslationCategory.allCases.map(\.rawValue) == [
            "entity",
            "entity_component",
            "title",
            "issues",
            "config",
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
        (.integrationSetupInfo, "integration/setup_info"),
    ])
    func aCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func everyCommandIsCovered() {
        #expect(DashboardServerCommand.allCases.count == 82)
        #expect(Set(DashboardServerCommand.allCases.map(\.rawValue)).count == 82)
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
        ])
    }

    @Test func theSettingsPagesOnlyReadWhatTheirListsShow() {
        #expect(ConfigPanelAppIntent.commands == [
            .areaRegistry, .floorRegistry, .deviceRegistry, .fullEntityRegistry, .configEntries, .labelRegistry,
            .categoryRegistry, .tags, .persons, .zones, .users, .related, .automationConfiguration,
            .scriptConfiguration,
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
            "frontend/subscribe_system_data", "config_entries/flow/subscribe", "weather/subscribe_forecast",
            "persistent_notification/subscribe", "todo/item/subscribe", "calendar/event/subscribe",
            "render_template", "timer_list/item/subscribe", "subscribe_events", "subscribe_bootstrap_progress",
        ])
    }
}
