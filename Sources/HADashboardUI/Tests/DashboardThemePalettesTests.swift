@testable import HADashboardUI
import Testing

/// The palettes worked out of the server's themes are worked out once for each version of a theme.
@MainActor
struct DashboardThemePalettesTests {
    @Test func aPaletteIsWorkedOutOnceForItsKey() {
        let palettes = DashboardThemePalettes()
        var made = 0

        _ = palettes.palette("ocean") {
            made += 1
            return HAThemePalette(id: "test", light: [:], dark: [:])
        }
        _ = palettes.palette("ocean") {
            made += 1
            return HAThemePalette(id: "test", light: [:], dark: [:])
        }
        _ = palettes.palette("sunset") {
            made += 1
            return HAThemePalette(id: "test", light: [:], dark: [:])
        }

        #expect(made == 2)
    }

    @Test func oldVersionsAreLetGoOnceThereAreMany() {
        let palettes = DashboardThemePalettes()
        var made = 0
        for index in 0 ... 33 {
            _ = palettes.palette("theme-\(index)") {
                made += 1
                return HAThemePalette(id: "test", light: [:], dark: [:])
            }
        }

        _ = palettes.palette("theme-0") {
            made += 1
            return HAThemePalette(id: "test", light: [:], dark: [:])
        }

        #expect(made == 35)
    }
}
