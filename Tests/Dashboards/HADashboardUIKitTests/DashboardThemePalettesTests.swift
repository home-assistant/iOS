@testable import HADashboardUIKit
import Testing

/// The palettes worked out of the server's themes are worked out once for each version of a theme.
@MainActor
struct DashboardThemePalettesTests {
    @Test func aPaletteIsWorkedOutOnceForItsKey() {
        let palettes = DashboardThemePalettes()
        var made = 0

        _ = palettes.palette("ocean") {
            made += 1
            return .frontend
        }
        _ = palettes.palette("ocean") {
            made += 1
            return .frontend
        }
        _ = palettes.palette("sunset") {
            made += 1
            return .frontend
        }

        #expect(made == 2)
    }

    /// Two servers' themes are at the same version and not the same.
    @Test func eachServerHasItsOwnPalettes() {
        let one = DashboardPreviewFixtures.context
        let other = DashboardContext(hass: one.hass, describer: one.describer)
        #expect(DashboardThemePalettes.identity(of: one) == DashboardThemePalettes.identity(of: one))
        #expect(DashboardThemePalettes.identity(of: one) != DashboardThemePalettes.identity(of: other))
    }

    @Test func twoServersThemesOfTheSameNameAreNotMixedUp() throws {
        func palette(_ color: String) throws -> HAThemePalette {
            let context = DashboardContext()
            context.themes = DashboardThemes(themes: ["home": .init(variables: ["primary-color": color])])
            return try #require(context.themePalette(named: "home"))
        }
        let (red, blue) = try (palette("#ff0000"), palette("#0000ff"))
        #expect(red.light["primary-color"] != nil)
        #expect(red.light["primary-color"] != blue.light["primary-color"])
    }

    @Test func oldVersionsAreLetGoOnceThereAreMany() {
        let palettes = DashboardThemePalettes()
        var made = 0
        for index in 0 ... 33 {
            _ = palettes.palette("theme-\(index)") {
                made += 1
                return .frontend
            }
        }

        _ = palettes.palette("theme-0") {
            made += 1
            return .frontend
        }

        #expect(made == 35)
    }

    @Test func theThemeOfAPaletteIsKeptBesideIt() {
        let palettes = DashboardThemePalettes()
        let ocean = DashboardThemePair(
            light: ResolvedTheme(name: "ocean", isDark: false, rules: ["lovelace-background": "teal"]),
            dark: ResolvedTheme(name: "ocean", isDark: true, rules: [:])
        )

        let palette = palettes.palette("ocean") { ocean }

        #expect(palettes.theme(of: palette) == ocean)
        #expect(palettes.theme(of: nil) == .frontend)
        #expect(palettes.theme(of: HAThemePalette(id: "other", light: [:], dark: [:])) == .frontend)
    }
}
