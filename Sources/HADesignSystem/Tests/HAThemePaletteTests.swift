@testable import HADesignSystem
import Testing

/// How a theme palette answers for one of the frontend's colour variables.
struct HAThemePaletteTests {
    private static let red = HAThemeRGBA(red: 255, green: 0, blue: 0)
    private static let darkRed = HAThemeRGBA(red: 128, green: 0, blue: 0)
    private static let blue = HAThemeRGBA(red: 0, green: 0, blue: 255, alpha: 0.5)

    private static let palette = HAThemePalette(
        id: "test",
        light: ["primary-color": red, "accent-color": blue],
        dark: ["primary-color": darkRed]
    )

    @Test func aVariableResolvesInEachMode() {
        #expect(Self.palette.color("primary-color", isDark: false) == Self.red)
        #expect(Self.palette.color("primary-color", isDark: true) == Self.darkRed)
    }

    /// Themes are written in CSS, where every variable starts with `--`; the palette stores them
    /// without it, and either spelling finds the same colour.
    @Test func theLeadingDashesAreOptional() {
        #expect(Self.palette.color("--primary-color", isDark: false) == Self.red)
        #expect(Self.palette.color("--primary-color", isDark: true) == Self.darkRed)
    }

    /// A theme's `modes.dark` only lists what it changes, so whatever it leaves out stays as in light
    /// mode, the way the frontend applies a dark mode on top of the light variables.
    @Test func darkModeFallsBackToTheLightColour() {
        #expect(Self.palette.color("accent-color", isDark: true) == Self.blue)
    }

    /// Light mode never borrows from dark mode.
    @Test func lightModeDoesNotFallBackToTheDarkColour() {
        let darkOnly = HAThemePalette(id: "dark-only", light: [:], dark: ["primary-color": Self.darkRed])
        #expect(darkOnly.color("primary-color", isDark: false) == nil)
    }

    @Test func anUnknownVariableHasNoColour() {
        #expect(Self.palette.color("state-icon-color", isDark: false) == nil)
        #expect(Self.palette.color("state-icon-color", isDark: true) == nil)
    }

    /// Two palettes are the same theme when their ids are, which is what lets a view skip redrawing
    /// when the server sends the same theme again without comparing hundreds of colours.
    @Test func palettesAreComparedByID() {
        let same = HAThemePalette(id: "test", light: [:], dark: [:])
        let other = HAThemePalette(id: "other", light: Self.palette.light, dark: Self.palette.dark)
        #expect(Self.palette == same)
        #expect(Self.palette.hashValue == same.hashValue)
        #expect(Self.palette != other)
    }

    @Test func opacityDefaultsToOpaque() {
        #expect(HAThemeRGBA(red: 1, green: 2, blue: 3).alpha == 1)
    }
}
