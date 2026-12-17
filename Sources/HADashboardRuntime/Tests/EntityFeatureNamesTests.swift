@testable import HADashboardRuntime
import Testing

/// What an entity can do, in words: the frontend's names for the bits of `supported_features`.
struct EntityFeatureNamesTests {
    @Test func theFeaturesAnEntitySupportsAreNamedInTheFrontendsOrder() {
        #expect(EntityFeatureNames.names(domain: "light", supportedFeatures: 4 | 32) == ["Effect", "Transition"])
        #expect(
            EntityFeatureNames.names(domain: "vacuum", supportedFeatures: 1024 | 8192 | 16384)
                == ["Clean spot", "Start", "Clean area"]
        )
        #expect(EntityFeatureNames.names(domain: "cover", supportedFeatures: 0) == [])
    }

    @Test func aDomainTheFrontendHasNoNamesForHasNone() {
        #expect(EntityFeatureNames.names(domain: "sensor", supportedFeatures: 3) == nil)
    }

    @Test func everyDomainTheFrontendNamesIsHere() {
        #expect(Set(EntityFeatureNames.features.keys) == [
            "ai_task", "alarm_control_panel", "assist_satellite", "calendar", "camera", "climate", "conversation",
            "cover", "fan", "humidifier", "lawn_mower", "light", "lock", "media_player", "notify", "remote", "siren",
            "timer_list", "todo", "update", "vacuum", "valve", "water_heater", "weather",
        ])
        // The bits are the server's: the runtime's own enums say the same.
        let vacuum = EntityFeatureNames.features["vacuum"] ?? []
        #expect(vacuum.map(\.bit) == VacuumFeature.allCases.map(\.rawValue))
    }
}
