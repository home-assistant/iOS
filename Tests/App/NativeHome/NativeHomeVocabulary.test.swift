@testable import HomeAssistant
@testable import Shared
import Testing

/// The names the dashboards use with a server are the server's own: a renamed case must not
/// change what is sent.
struct NativeHomeVocabularyTests {
    @Test func systemDataKeysAreTheFrontends() {
        #expect(FrontendSystemDataKey.allCases.map(\.rawValue) == [
            "home",
            "security",
            "maintenance",
            "climate",
            "light",
        ])
    }

    @Test func theAttributesStrategiesReadAreSpelledAsTheServerSendsThem() {
        #expect(Set(StrategyStateAttribute.allCases.map(\.rawValue)) == [
            "device_class", "supported_features", "supported_color_modes", "entity_id",
        ])
    }

    @Test func frontendUserDataAndTranslationsAreNamedAsTheServerNamesThem() {
        #expect(FrontendUserDataKey.allCases.map(\.rawValue) == ["language"])
        #expect(FrontendTranslationCategory.allCases.map(\.rawValue) == ["entity", "entity_component"])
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
        (.entityRegistryEntry, "config/entity_registry/get"),
        (.updateEntityRegistryEntry, "config/entity_registry/update"),
        (.removeEntityRegistryEntry, "config/entity_registry/remove"),
    ])
    func aCommandIsSentByItsWebSocketName(command: DashboardServerCommand, name: String) {
        #expect(command.rawValue == name)
    }

    @Test func everyCommandIsCovered() {
        #expect(DashboardServerCommand.allCases.count == 22)
    }

    @Test func serverComponentsAreNamedAsTheServerListsThem() {
        #expect(ServerComponent.allCases.map(\.rawValue) == ["energy", "usage_prediction", "conversation"])
    }

    @Test func subscriptionsAreNamedAsTheServerNamesThem() {
        #expect(Set(DashboardServerSubscription.allCases.map(\.rawValue)) == [
            "frontend/subscribe_system_data", "config_entries/flow/subscribe", "weather/subscribe_forecast",
            "persistent_notification/subscribe",
        ])
    }
}
