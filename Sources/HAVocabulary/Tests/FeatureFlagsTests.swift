@testable import HAVocabulary
import Testing

/// The feature flags are the server's bits: a changed value would read every entity wrong.
struct FeatureFlagsTests {
    @Test func theFlagsAreTheServersBits() {
        #expect(LightFeature.allCases.map(\.rawValue) == [4, 8, 32])
        #expect(HumidifierFeature.allCases.map(\.rawValue) == [1])
        #expect(FanFeature.allCases.map(\.rawValue) == [1, 2, 4, 8, 16, 32])
        #expect(VacuumFeature.allCases.map(\.rawValue) == [
            1, 2, 4, 8, 16, 32, 128, 256, 512, 1024, 2048, 4096, 8192, 16384,
        ])
        #expect(LawnMowerFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(ClimateEntityFeature.presetMode.rawValue == 16)
        #expect(ClimateEntityFeature.swingHorizontalMode.rawValue == 512)
    }

    @Test func aFlagIsSupportedWhenItsBitIsSet() {
        #expect(FanFeature.presetMode.isSupported(by: 8 | 1))
        #expect(!FanFeature.direction.isSupported(by: 8 | 1))
    }

    @Test func aDomainIsReadFromAnEntityId() {
        #expect(Domain(entityId: "input_select.ventilation") == .inputSelect)
        #expect(Domain(entityId: "not_a_domain.thing") == nil)
        #expect(Service.selectOption.rawValue == "select_option")
    }
}
