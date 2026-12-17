@testable import HADashboardUI
import Testing

/// The vocabularies the details of thermostats, water heaters and lights share with the server and
/// the frontend.
struct DetailsVocabularyTests {
    // MARK: - Thermostats

    @Test func aThermostatsActionsAreCores() {
        #expect(HvacAction.allCases.map(\.rawValue) == [
            "cooling", "defrosting", "drying", "fan", "heating", "idle", "off", "preheating",
        ])
    }

    @Test(arguments: [
        (HvacAction.cooling, "cool"), (.defrosting, "heat"), (.drying, "dry"), (.fan, "fan_only"),
        (.heating, "heat"), (.idle, "off"), (.off, "off"), (.preheating, "heat"),
    ])
    func anActionTakesItsModesColour(action: HvacAction, mode: String) {
        #expect(action.mode == mode)
    }

    @Test func everyActionButOffHasAMarker() {
        #expect(HvacAction.allCases.filter { $0.icon == nil } == [.off])
        #expect(HvacAction.allCases.filter { !$0.isWorking } == [.idle, .off])
    }

    // MARK: - Water heaters

    @Test func aWaterHeatersVocabularyIsTheServers() {
        #expect(WaterHeaterFeature.allCases.map(\.rawValue) == [1, 2, 4, 8])
        #expect(WaterHeaterAwayMode.allCases.map(\.rawValue) == ["on", "off"])
        #expect(WaterHeaterOperationMode.allCases.map(\.rawValue) == [
            "electric", "gas", "heat_pump", "eco", "performance", "high_demand", "off",
        ])
    }

    @Test func aWaterHeatersModesAreListedInTheFrontendsOrder() {
        #expect(WaterHeaterOperationMode.sorted(["off", "eco", "electric"]) == ["electric", "eco", "off"])
        // A mode the app does not know goes last, where the heater put it.
        #expect(WaterHeaterOperationMode.sorted(["turbo", "off", "boost", "gas"]) == ["gas", "off", "turbo", "boost"])
    }

    // MARK: - A light's favourite colours

    @Test func aLightWithWhitesIsOfferedFourAcrossItsRange() {
        let colors = LightFavoriteColor.defaults(
            supportsColorTemperature: true,
            supportsColor: false,
            kelvinRange: 2000 ... 6500
        )
        #expect(colors == [
            .temperature(kelvin: 2000), .temperature(kelvin: 3500), .temperature(kelvin: 5000),
            .temperature(kelvin: 6500),
        ])
    }

    @Test func aLightWithColoursIsOfferedFourOnTopOfItsWhites() {
        let colors = LightFavoriteColor.defaults(
            supportsColorTemperature: true,
            supportsColor: true,
            kelvinRange: 2700 ... 6500
        )
        #expect(colors.count == 8)
        #expect(colors.first == .temperature(kelvin: 2700))
        #expect(Array(colors.suffix(4)) == LightFavoriteColor.colored)
    }

    @Test func aLightWithColoursOnlyHasItsWhitesAsColours() {
        let colors = LightFavoriteColor.defaults(
            supportsColorTemperature: false,
            supportsColor: true,
            kelvinRange: 2000 ... 6500
        )
        #expect(colors.count == 8)
        // 6500 K is very nearly white.
        #expect(colors[3] == .rgb(red: 255, green: 254, blue: 250))
        #expect(colors[0].channels.red == 255)
    }

    @Test func aLightThatOnlyDimsHasNoFavourites() {
        #expect(LightFavoriteColor.defaults(
            supportsColorTemperature: false,
            supportsColor: false,
            kelvinRange: 2000 ... 6500
        ).isEmpty)
    }

    @Test func aFavouriteIsSentAsWhatItIs() {
        #expect(LightFavoriteColor.temperature(kelvin: 3500).serviceData == ["color_temp_kelvin": 3500])
        #expect(LightFavoriteColor.rgb(red: 255, green: 110, blue: 84).serviceData == ["rgb_color": [255, 110, 84]])
    }

    @Test func onlyAPaleColourIsOutlined() {
        #expect(LightFavoriteColor.rgb(red: 255, green: 255, blue: 255).isPale)
        #expect(LightFavoriteColor.temperature(kelvin: 6500).isPale)
        #expect(!LightFavoriteColor.rgb(red: 255, green: 110, blue: 84).isPale)
        #expect(!LightFavoriteColor.temperature(kelvin: 2000).isPale)
    }
}
