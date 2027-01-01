@testable import HADashboardUIKit
import Testing

/// The colours a light offers to set with one tap: the frontend's default favourites.
struct LightFavoriteColorTests {
    @Test func aLightWithWhitesOffersFourAcrossItsRangeThenTheColours() {
        let favorites = LightFavoriteColor.defaults(
            supportsColorTemperature: true,
            supportsColor: true,
            kelvinRange: 2700 ... 6000
        )

        #expect(favorites == [
            .temperature(kelvin: 2700),
            .temperature(kelvin: 3800),
            .temperature(kelvin: 4900),
            .temperature(kelvin: 6000),
        ] + LightFavoriteColor.colored)
    }

    @Test func aLightWithOnlyColoursOffersItsWhitesAsColours() {
        let favorites = LightFavoriteColor.defaults(
            supportsColorTemperature: false,
            supportsColor: true,
            kelvinRange: 2700 ... 6000
        )

        #expect(favorites.count == 8)
        #expect(favorites.prefix(4).allSatisfy {
            if case .rgb = $0 {
                return true
            }
            return false
        })
        #expect(Array(favorites.suffix(4)) == LightFavoriteColor.colored)
    }

    @Test func aLightWithOnlyWhitesOffersNoColours() {
        let favorites = LightFavoriteColor.defaults(
            supportsColorTemperature: true,
            supportsColor: false,
            kelvinRange: 2000 ... 5000
        )

        #expect(favorites == [2000, 3000, 4000, 5000].map { .temperature(kelvin: $0) })
        #expect(
            LightFavoriteColor.defaults(
                supportsColorTemperature: false,
                supportsColor: false,
                kelvinRange: 2000 ... 5000
            )
            .isEmpty
        )
    }

    @Test func aFavouriteSetsTheLightByItsKind() {
        #expect(LightFavoriteColor.temperature(kelvin: 3000).serviceData == ["color_temp_kelvin": .number(3000)])
        #expect(LightFavoriteColor.rgb(red: 1, green: 2, blue: 3).serviceData == [
            "rgb_color": .array([.number(1), .number(2), .number(3)]),
        ])
        #expect(LightFavoriteColor.temperature(kelvin: 3000).id == "kelvin-3000")
        #expect(LightFavoriteColor.rgb(red: 1, green: 2, blue: 3).id == "rgb-1-2-3")
    }

    @Test func onlyAPaleColourNeedsAnOutline() {
        #expect(LightFavoriteColor.rgb(red: 255, green: 255, blue: 255).isPale)
        #expect(LightFavoriteColor.temperature(kelvin: 6500).isPale)
        #expect(!LightFavoriteColor.rgb(red: 255, green: 110, blue: 84).isPale)
        #expect(!LightFavoriteColor.rgb(red: 0, green: 0, blue: 0).isPale)
    }

    @MainActor @Test func aLightOffersTheFavouritesSavedInItsSettingsInEachForm() throws {
        let light = try #require(DashboardPreviewFixtures.entity("light.desk", "on", [
            "supported_color_modes": ["color_temp", "hs"],
            "min_color_temp_kelvin": 2200,
            "max_color_temp_kelvin": 6500,
        ]))
        let entry = HADashboardValue(any: ["options": ["light": ["favorite_colors": [
            ["color_temp_kelvin": 2700],
            ["hs_color": [200, 80]],
            ["rgb_color": [255, 64, 64]],
            ["rgbw_color": [0, 0, 255, 100]],
            ["rgbww_color": [0, 200, 0, 60, 60]],
            ["xy_color": [0.3, 0.3]],
        ]]]])
        let favorites = LightFavoriteColor.favorites(entry: entry, light: light)
        #expect(favorites == [
            .temperature(kelvin: 2700),
            .hs(hue: 200, saturation: 80),
            .rgb(red: 255, green: 64, blue: 64),
            .rgbw(red: 0, green: 0, blue: 255, white: 100),
            .rgbww(red: 0, green: 200, blue: 0, coldWhite: 60, warmWhite: 60, kelvinRange: 2200 ... 6500),
        ])
        // What `ha-favorite-color-button` paints each in: `hs2rgb`, `rgbw2rgb` and `rgbww2rgb`.
        #expect(favorites.map { [$0.channels.red, $0.channels.green, $0.channels.blue] }.dropFirst(1) == [
            [51, 187, 255], [255, 64, 64], [72, 72, 255], [49, 200, 25],
        ])
        #expect(favorites[1].serviceData == ["hs_color": .array([.number(200), .number(80)])])
        #expect(favorites[3].serviceData == ["rgbw_color": .array([0, 0, 255, 100].map { .number($0) })])
        #expect(favorites[4].serviceData == ["rgbww_color": .array([0, 200, 0, 60, 60].map { .number($0) })])
    }

    @MainActor @Test func aLightWithoutSavedFavouritesOffersTheDefaultsAndOneTheRegistryDoesNotKnowNone() throws {
        let light = try #require(DashboardPreviewFixtures.entity("light.desk", "on", [
            "supported_color_modes": ["color_temp"],
        ]))
        #expect(
            LightFavoriteColor.favorites(
                entry: HADashboardValue(any: ["options": [:] as [String: Any]]),
                light: light
            )
                == [2700, 3967, 5233, 6500].map { .temperature(kelvin: $0) }
        )
        #expect(LightFavoriteColor.favorites(entry: nil, light: light).isEmpty)
    }
}
