@testable import HADashboardRuntime
import Testing

/// The colour arithmetic themes are derived with: Lab, OKLCH, contrast and palettes.
struct ThemeColorMathTests {
    private let primary = ThemeColor(red: 3, green: 169, blue: 244)

    @Test func aColourComesBackFromLab() {
        for color in [primary, ThemeColor(red: 0, green: 0, blue: 0), ThemeColor(red: 255, green: 255, blue: 255)] {
            #expect(ThemeColorMath.color(ThemeColorMath.lab(color)) == color)
        }
    }

    @Test func darkeningAndBrighteningMoveTheLightnessByEighteenPointsAStep() {
        let lab = ThemeColorMath.lab(primary)

        #expect(ThemeColorMath.darken(lab).l == lab.l - 18)
        #expect(ThemeColorMath.darken(lab, by: 2).l == lab.l - 36)
        #expect(ThemeColorMath.brighten(lab).l == lab.l + 18)
        #expect(ThemeColorMath.darken(lab).a == lab.a)
    }

    @Test func aColourComesBackFromOKLCHWithinRounding() {
        let back = ThemeColorMath.color(ThemeColorMath.oklch(primary))

        #expect(abs(back.red - primary.red) < 0.5)
        #expect(abs(back.green - primary.green) < 0.5)
        #expect(abs(back.blue - primary.blue) < 0.5)
        #expect(ThemeColorMath.oklch(ThemeColor(red: 128, green: 128, blue: 128)).c < 0.0001)
    }

    @Test func contrastIsWCAGs() {
        let black = ThemeColor(red: 0, green: 0, blue: 0)
        let white = ThemeColor(red: 255, green: 255, blue: 255)

        #expect(ThemeColorMath.luminance(black) == 0)
        #expect(abs(ThemeColorMath.luminance(white) - 1) < 0.0001)
        #expect(abs(ThemeColorMath.contrast(black, white) - 21) < 0.001)
        #expect(ThemeColorMath.contrast(white, black) == ThemeColorMath.contrast(black, white))
        #expect(ThemeColorMath.contrast(primary, primary) == 1)
    }

    @Test func aPaletteGoesFromDarkestToLightestWithTheColourInTheMiddle() {
        let palette = ThemeColorMath.palette(of: primary, label: "primary")

        #expect(palette.keys.sorted() == [5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95].map { "ha-color-primary-\($0)" }
            .sorted())
        #expect(palette["ha-color-primary-50"] == primary.hex)
        let lightness = [5, 20, 50, 80, 95].compactMap { step in
            palette["ha-color-primary-\(step)"].flatMap(ThemeColor.init(css:)).map(ThemeColorMath.luminance)
        }
        #expect(lightness == lightness.sorted())
        #expect(lightness.count == 5)
    }
}
