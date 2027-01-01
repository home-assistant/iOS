@testable import HADashboardUIKit
import SwiftUI
import Testing

/// Which of a palette's colours are the theme's doing: text only changes colour for those.
struct ThemePaletteOwnColorTests {
    private static func palette(_ variables: [String: String], dark: [String: String]? = nil) -> HAThemePalette {
        let themes = DashboardThemes(themes: ["test": .init(variables: variables, light: [:], dark: dark)])
        return HAThemePalette(
            id: "test",
            light: ThemeEngine.resolve(themes: themes, themeName: "test", isDark: false),
            dark: ThemeEngine.resolve(themes: themes, themeName: "test", isDark: true)
        )
    }

    /// LCARS in light mode, which sets the text colour in no mode in particular.
    @Test func aTextColourTheThemeSetsIsItsOwn() {
        let palette = Self.palette(["primary-text-color": "#ff9900"])

        #expect(palette.ownColor("primary-text-color", isDark: false) == HAThemeRGBA(red: 255, green: 153, blue: 0))
        #expect(palette.ownColor("secondary-text-color", isDark: false) == nil)
    }

    @Test func oneSetInDarkModeAloneIsItsOwnInDarkMode() {
        let palette = Self.palette([:], dark: ["primary-text-color": "#ff9900"])

        #expect(palette.ownColor("primary-text-color", isDark: false) == nil)
        #expect(palette.ownColor("primary-text-color", isDark: true) != nil)
    }

    @Test func theFrontendsThemeHasNoneOfItsOwn() {
        let palette = HAThemePalette(id: "default", light: .light, dark: .dark)

        #expect(palette.lightOwn.isEmpty)
        #expect(palette.darkOwn.isEmpty)
    }

    /// Writing down what the frontend has anyway is not a colour of its own.
    @Test func theSameColourAsTheFrontendsIsNot() throws {
        let color = try #require(ResolvedTheme.light.value(of: "primary-text-color"))

        #expect(Self.palette(["primary-text-color": color]).ownColor("primary-text-color", isDark: false) == nil)
    }
}
