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
