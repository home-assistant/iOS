import Foundation
@testable import HAVocabulary
import Testing

/// A climate entity read from its state and attributes, as `JSONSerialization` hands them over.
struct ClimateControlStateTests {
    @Test func everyFieldIsReadFromItsAttribute() {
        let state = ClimateControlState(state: "heat", attributes: ClimateFixtures.thermostat)
        #expect(state.hvacMode == "heat")
        #expect(state.hvacModes == ["off", "heat", "cool", "heat_cool"])
        #expect(state.hvacAction == "heating")
        #expect(state.currentTemperature == 19.5)
        #expect(state.targetTemperature == 21)
        #expect(state.targetTemperatureLow == 18)
        #expect(state.targetTemperatureHigh == 24)
        #expect(state.minTemperature == 5)
        #expect(state.maxTemperature == 30)
        #expect(state.temperatureStep == 0.1)
        #expect(state.fanMode == "auto")
        #expect(state.fanModes == ["auto", "low", "high"])
        #expect(state.swingMode == "off")
        #expect(state.swingModes == ["off", "vertical"])
        #expect(state.presetMode == "eco")
        #expect(state.presetModes == ["eco", "comfort"])
        #expect(state.currentHumidity == 45)
        #expect(state.targetHumidity == 50)
        #expect(state.minHumidity == 20)
        #expect(state.maxHumidity == 80)
        #expect(state.features == [.targetTemperature, .targetTemperatureRange, .fanMode, .presetMode, .swingMode])
    }

    @Test func missingAttributesTakeTheServersDefaults() {
        let state = ClimateControlState(state: "off", attributes: [:])
        #expect(state.hvacModes.isEmpty)
        #expect(state.targetTemperature == nil)
        #expect(state.minTemperature == ClimateControlState.defaultMinTemperature)
        #expect(state.maxTemperature == ClimateControlState.defaultMaxTemperature)
        #expect(state.temperatureStep == ClimateControlState.defaultTemperatureStep)
        #expect(state.minHumidity == ClimateControlState.defaultMinHumidity)
        #expect(state.maxHumidity == ClimateControlState.defaultMaxHumidity)
        #expect(state.features.isEmpty)
        #expect(!state.supportsHvacModes)
    }

    @Test func numbersWrittenAsTextAreRead() {
        let state = ClimateControlState(state: "cool", attributes: ["temperature": "22.5", "min_temp": "not a number"])
        #expect(state.targetTemperature == 22.5)
        #expect(state.minTemperature == ClimateControlState.defaultMinTemperature)
    }

    @Test func listsWithSomethingOtherThanTextKeepTheText() {
        let state = ClimateControlState(state: "heat", attributes: ["preset_modes": ["eco", 3, NSNull(), "away"]])
        #expect(state.presetModes == ["eco", "away"])
    }

    @Test func aModeNeedsItsFeatureBitAndSomethingToChooseFrom() {
        let withoutModes = ClimateControlState(state: "heat", attributes: ["supported_features": 8 | 16 | 32 | 512])
        #expect(!withoutModes.supportsFanMode)
        #expect(!withoutModes.supportsPresetMode)
        #expect(!withoutModes.supportsSwingMode)
        #expect(!withoutModes.supportsSwingHorizontalMode)

        let withoutBits = ClimateControlState(
            state: "heat",
            attributes: ["fan_modes": ["auto"], "preset_modes": ["eco"]]
        )
        #expect(!withoutBits.supportsFanMode)
        #expect(!withoutBits.supportsPresetMode)

        let full = ClimateControlState(state: "heat", attributes: ClimateFixtures.thermostat)
        #expect(full.supportsTargetTemperature)
        #expect(full.supportsTargetTemperatureRange)
        #expect(!full.supportsTargetHumidity)
        #expect(full.supportsFanMode)
        #expect(full.supportsPresetMode)
        #expect(full.supportsSwingMode)
        #expect(!full.supportsSwingHorizontalMode)
        #expect(full.supportsHvacModes)
    }

    @Test func valuesAreClampedToTheEntitysRange() {
        let state = ClimateControlState(state: "heat", attributes: ClimateFixtures.thermostat)
        #expect(state.clampTemperature(2) == 5)
        #expect(state.clampTemperature(22) == 22)
        #expect(state.clampTemperature(31) == 30)
        #expect(state.clampHumidity(10) == 20)
        #expect(state.clampHumidity(95) == 80)
    }

    @Test func wholeTemperaturesAndHumiditiesHaveNoDecimals() {
        #expect(ClimateControlState.formatTemperature(21) == "21°")
        #expect(ClimateControlState.formatHumidity(45) == "45%")
    }

    @Test(arguments: [("fan_only", "Fan only"), ("eco", "Eco"), ("", ""), ("high_low_mid", "High low mid")])
    func aModeWithoutATranslationReadsAsWords(mode: String, name: String) {
        #expect(ClimateControlState.displayName(forMode: mode) == name)
    }

    @Test func theFeaturesAreReadFromTheirAttribute() {
        #expect(ClimateEntityFeature(attributes: ["supported_features": 385]) == [
            .targetTemperature,
            .turnOff,
            .turnOn,
        ])
        #expect(ClimateEntityFeature(attributes: ["supported_features": "385"]).isEmpty)
    }

    @Test func theHvacModesAreTheServersNames() {
        #expect(ClimateHvacMode.allCases.map(\.rawValue) == [
            "off", "heat", "cool", "heat_cool", "auto", "dry", "fan_only",
        ])
    }
}
