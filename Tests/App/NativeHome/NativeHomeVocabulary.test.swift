@testable import HomeAssistant
@testable import Shared
import Testing

/// The names the dashboards use with a server are the server's own: a renamed case must not
/// change what is sent.
struct NativeHomeVocabularyTests {
    @Test func frontendUserDataAndTranslationsAreNamedAsTheServerNamesThem() {
        #expect(FrontendUserDataKey.allCases.map(\.rawValue) == ["language", "theme"])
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
    ])
    func aCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func everyCommandIsCovered() {
        #expect(DashboardServerCommand.allCases.count == 43)
        #expect(DashboardServerCommand.browseMediaPlayer.rawValue == "media_player/browse_media")
        #expect(DashboardServerCommand.browseMediaSource.rawValue == "media_source/browse_media")
        #expect(DashboardServerCommand.resolveMediaSource.rawValue == "media_source/resolve_media")
        #expect(DashboardServerCommand.ignoreRepairsIssue.rawValue == "repairs/ignore_issue")
        #expect(DashboardServerCommand.ignoreConfigFlow.rawValue == "config_entries/ignore_flow")
        #expect(DashboardServerCommand.moveTodoItem.rawValue == "todo/item/move")
    }

    @Test func serverComponentsAreNamedAsTheServerListsThem() {
        #expect(ServerComponent.allCases.map(\.rawValue) == ["energy", "usage_prediction", "conversation"])
    }

    @Test func subscriptionsAreNamedAsTheServerNamesThem() {
        #expect(Set(DashboardServerSubscription.allCases.map(\.rawValue)) == [
            "frontend/subscribe_system_data", "config_entries/flow/subscribe", "weather/subscribe_forecast",
            "persistent_notification/subscribe", "todo/item/subscribe", "calendar/event/subscribe",
        ])
    }
}
