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

    /// The values of the frontend's `src/data/*.ts` enums, and core's where the frontend has fewer.
    @Test func theOtherFlagsAreTheServersBitsToo() {
        #expect(CoverFeature.allCases.map(\.rawValue) == [1, 2, 4, 8, 16, 32, 64, 128])
        #expect(ValveFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(LockFeature.allCases.map(\.rawValue) == [1])
        #expect(WaterHeaterFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(CalendarEntityFeature.allCases.map(\.rawValue) == [1, 2, 4])
        #expect(TodoListFeature.allCases.map(\.rawValue) == [1, 2, 4, 8, 16, 32, 64])
        #expect(MediaPlayerFeature.allCases.map(\.rawValue) == [
            1, 2, 4, 8, 16, 32, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536,
            131_072, 262_144, 524_288, 1_048_576, 2_097_152, 4_194_304,
        ])
        #expect([
            ClimateEntityFeature.targetTemperature, .targetTemperatureRange, .targetHumidity, .fanMode, .presetMode,
            .swingMode, .auxHeat, .turnOff, .turnOn, .swingHorizontalMode,
        ].map(\.rawValue) == [1, 2, 4, 8, 16, 32, 64, 128, 256, 512])
    }

    @Test func aFlagIsSupportedWhenItsBitIsSet() {
        #expect(FanFeature.presetMode.isSupported(by: 8 | 1))
        #expect(!FanFeature.direction.isSupported(by: 8 | 1))
    }

    @Test func noFlagIsSupportedWithoutFeatures() {
        #expect(!CoverFeature.allCases.contains { $0.isSupported(by: 0) })
        #expect(!MediaPlayerFeature.allCases.contains { $0.isSupported(by: 0) })
        #expect(!VacuumFeature.allCases.contains { $0.isSupported(by: 0) })
    }

    @Test func everyFlagIsSupportedWhenEveryBitIsSet() {
        #expect(CoverFeature.allCases.allSatisfy { $0.isSupported(by: 255) })
        #expect(ValveFeature.allCases.allSatisfy { $0.isSupported(by: 15) })
        #expect(WaterHeaterFeature.allCases.allSatisfy { $0.isSupported(by: 15) })
        #expect(TodoListFeature.allCases.allSatisfy { $0.isSupported(by: 127) })
        #expect(CalendarEntityFeature.allCases.allSatisfy { $0.isSupported(by: 7) })
    }

    /// A cover that opens, closes and stops (11) but has no position.
    @Test func onlyTheSetBitsAreSupported() {
        let supported = CoverFeature.allCases.filter { $0.isSupported(by: 11) }
        #expect(supported == [.open, .close, .stop])
        let player = MediaPlayerFeature.allCases.filter { $0.isSupported(by: 16573) }
        #expect(player == [.pause, .volumeSet, .volumeMute, .previousTrack, .nextTrack, .turnOn, .play])
    }

    @Test func aDomainIsReadFromAnEntityId() {
        #expect(Domain(entityId: "input_select.ventilation") == .inputSelect)
        #expect(Domain(entityId: "not_a_domain.thing") == nil)
        #expect(Service.selectOption.rawValue == "select_option")
    }
}
