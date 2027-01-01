@testable import HADashboardUIKit
import Testing

/// What the details draw in the design system's terms: a mower by what it is doing, and the
/// colours a light keeps at hand.
struct DetailsDrawingTests {
    // MARK: - Lawn mowers

    @Test(arguments: [
        (LawnMowerState.mowing, HARobotVisualState.active), (.returning, .returning), (.paused, .paused),
        (.docked, .docked), (.error, .error), (.idle, .idle), (.unavailable, .idle),
    ])
    func aMowerIsDrawnByWhatItIsDoing(state: LawnMowerState, visual: HARobotVisualState) {
        #expect(state.visualState == visual)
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
