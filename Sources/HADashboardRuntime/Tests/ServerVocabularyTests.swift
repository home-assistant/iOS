@testable import HADashboardRuntime
import Testing

/// The names the dashboards use with a server are the server's own: a renamed case must not
/// change what is sent.
struct ServerVocabularyTests {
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
}
