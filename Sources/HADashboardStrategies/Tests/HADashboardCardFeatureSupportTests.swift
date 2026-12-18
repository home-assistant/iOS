import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// Which control an area tile gets: the feature checks of the frontend's
/// `computeAreaTileCardConfig`.
struct HADashboardCardFeatureSupportTests {
    private func feature(_ entityId: String, _ attributes: [String: HADashboardValue] = [:]) -> String? {
        HADashboardCardFeatureSupport.featureType(
            for: DashboardEntityState(entityId: entityId, state: "on", attributes: attributes)
        )
    }

    @Test func aLightWithBrightnessGetsTheBrightnessSlider() {
        for mode in ["brightness", "color_temp", "hs", "xy", "rgb", "rgbw", "rgbww", "white"] {
            #expect(feature("light.a", ["supported_color_modes": [.string(mode)]]) == "light-brightness", "\(mode)")
        }
        #expect(feature("light.a", ["supported_color_modes": ["onoff"]]) == nil)
        #expect(feature("light.a") == nil)
    }

    @Test func aCoverThatOpensOrClosesGetsItsButtons() {
        #expect(feature("cover.a", ["supported_features": 1]) == "cover-open-close")
        #expect(feature("cover.a", ["supported_features": 2]) == "cover-open-close")
        #expect(feature("cover.a", ["supported_features": 4]) == nil)
    }

    @Test func aThermostatOrWaterHeaterWithATargetGetsTheTargetTemperature() {
        #expect(feature("climate.a", ["supported_features": 1]) == "target-temperature")
        #expect(feature("climate.a", ["supported_features": 2]) == "target-temperature")
        #expect(feature("climate.a", ["supported_features": 8]) == nil)
        #expect(feature("water_heater.a", ["supported_features": 1]) == "target-temperature")
        #expect(feature("water_heater.a", ["supported_features": 2]) == nil)
    }

    @Test func aFanWithSpeedsGetsTheSpeed() {
        #expect(feature("fan.a", ["supported_features": 1]) == "fan-speed")
        #expect(feature("fan.a", ["supported_features": 2]) == nil)
    }

    @Test func alarmsAndLocksAlwaysGetTheirControls() {
        #expect(feature("alarm_control_panel.a") == "alarm-modes")
        #expect(feature("lock.a") == "lock-commands")
    }

    @Test func otherDomainsGetAPlainTile() {
        #expect(feature("switch.a", ["supported_features": 1]) == nil)
        #expect(feature("sensor.a") == nil)
    }

    @Test func aCameraGetsItsPictureInsteadOfATile() {
        let card = HADashboardStrategyCards.areaTile(for: "camera.driveway", in: FixtureHome.snapshot)
        #expect(card == [
            "type": "picture-entity",
            "entity": "camera.driveway",
            "show_state": false,
            "show_name": false,
            "grid_options": ["columns": 6, "rows": 2],
        ])
        #expect(HADashboardStrategyCards.favoriteSize("camera.driveway") == 2)
        #expect(HADashboardStrategyCards.favoriteSize("light.kitchen") == 1)
    }
}
