@testable import HADashboardUIKit
import HAKit
import Testing

/// The colours picked for a light's favourites.
@MainActor
struct LightFavoriteColorPickingTests {
    private func light(_ attributes: [String: Any]) throws -> HAEntity {
        try #require(DashboardPreviewFixtures.entity("light.a", "on", attributes))
    }

    @Test func aNewFavouriteStartsFromTheColourTheLightHas() throws {
        let white = try light(["color_mode": "color_temp", "color_temp_kelvin": 3000, "hs_color": [30, 40]])
        let color = try light(["color_mode": "xy", "hs_color": [30, 40], "rgb_color": [1, 2, 3]])
        let channels = try light(["color_mode": "rgbw", "rgbw_color": [1, 2, 3, 4], "rgb_color": [9, 9, 9]])
        let off = try light(["supported_color_modes": ["hs"]])
        #expect(LightFavoriteColor(current: white) == .temperature(kelvin: 3000))
        #expect(LightFavoriteColor(current: color) == .hs(hue: 30, saturation: 40))
        #expect(LightFavoriteColor(current: channels) == .rgbw(red: 1, green: 2, blue: 3, white: 4))
        #expect(LightFavoriteColor(current: off) == nil)
    }

    @Test func aColourOfTheWheelIsInTheFormTheLightTakes() throws {
        let hs = try light(["supported_color_modes": ["hs", "color_temp"]])
        let rgb = try light(["supported_color_modes": ["rgb"]])
        let rgbw = try light(["supported_color_modes": ["rgbw"], "rgbw_color": [1, 2, 3, 40]])
        let rgbww = try light(["supported_color_modes": ["rgbww"]])
        #expect(LightFavoriteColor(hue: 240, saturation: 1, for: hs) == .hs(hue: 240, saturation: 100))
        #expect(LightFavoriteColor(hue: 240, saturation: 1, for: rgb) == .rgb(red: 0, green: 0, blue: 255))
        #expect(LightFavoriteColor(hue: 0, saturation: 1, for: rgbw) == .rgbw(red: 255, green: 0, blue: 0, white: 40))
        #expect(LightFavoriteColor(hue: 120, saturation: 1, for: rgbww) == .rgbww(
            red: 0, green: 255, blue: 0, coldWhite: 0, warmWhite: 0, kelvinRange: 2700 ... 6500
        ))
    }

    @Test func aColourIsFoundOnTheWheelAndWritten() {
        let position = LightFavoriteColor.rgb(red: 0, green: 0, blue: 255).hueAndSaturation
        #expect(position.hue == 240)
        #expect(position.saturation == 1)
        #expect(LightFavoriteColor.hs(hue: 30, saturation: 40).hueAndSaturation.saturation == 0.4)
        #expect(LightFavoriteColor.rgb(red: 0, green: 10, blue: 255).text == "#000AFF")
        #expect(LightFavoriteColor.temperature(kelvin: 2700).text == "2700 K")
    }
}
