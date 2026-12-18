@testable import HADashboardUI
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
        #expect(LightFavoriteColor.defaults(
            supportsColorTemperature: false,
            supportsColor: false,
            kelvinRange: 2000 ... 5000
        )
        .isEmpty)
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
}
