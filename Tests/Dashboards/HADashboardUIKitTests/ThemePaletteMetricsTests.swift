@testable import HADashboardUIKit
import Testing

/// What reaches the design system of a theme's card surface: the variables the frontend's
/// `ha-card` reads, resolved in each mode.
struct ThemePaletteMetricsTests {
    private static func palette(_ variables: [String: String], dark: [String: String]? = nil) -> HAThemePalette {
        let themes = DashboardThemes(themes: ["test": .init(variables: variables, light: [:], dark: dark)])
        return HAThemePalette(
            id: "test",
            light: ThemeEngine.resolve(themes: themes, themeName: "test", isDark: false),
            dark: ThemeEngine.resolve(themes: themes, themeName: "test", isDark: true)
        )
    }

    /// Frosted Glass's card, as its YAML writes it: through variables of its own.
    @Test func aCardsRadiusBorderAndShadowAreResolved() {
        let palette = Self.palette([
            "glass-radius": "18px",
            "glass-depth": "0px 4px 12px rgba(0, 0, 0, 0.2)",
            "ha-card-background": "transparent",
            "ha-card-border-radius": "var(--glass-radius)",
            "ha-card-border-width": "0.5px",
            "ha-card-border-color": "rgba(255, 255, 255, 0.3)",
            "ha-card-box-shadow": "inset 0 1px 0 rgba(255, 255, 255, 0.3), var(--glass-depth)",
        ])

        for isDark in [false, true] {
            #expect(palette.length("ha-card-border-radius", isDark: isDark) == 18)
            #expect(palette.length("ha-card-border-width", isDark: isDark) == 0.5)
            #expect(
                palette
                    .color("ha-card-background", isDark: isDark) == HAThemeRGBA(red: 0, green: 0, blue: 0, alpha: 0)
            )
            #expect(
                palette.color("ha-card-border-color", isDark: isDark)
                    == HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.3)
            )
            #expect(palette.shadows("ha-card-box-shadow", isDark: isDark) == [
                HAThemeShadow(
                    x: 0,
                    y: 1,
                    color: HAThemeRGBA(red: 255, green: 255, blue: 255, alpha: 0.3),
                    isInset: true
                ),
                HAThemeShadow(x: 0, y: 4, blur: 12, color: HAThemeRGBA(red: 0, green: 0, blue: 0, alpha: 0.2)),
            ])
        }
    }

    /// Metrology's card: square, borderless and without a shadow, each said outright.
    @Test func zeroAndNoneReachTheDesignSystemAsValues() {
        let palette = Self.palette([
            "ha-card-border-radius": "0",
            "ha-card-border-width": "0px",
            "ha-card-box-shadow": "none",
        ])

        #expect(palette.length("ha-card-border-radius", isDark: false) == 0)
        #expect(palette.length("ha-card-border-width", isDark: false) == 0)
        #expect(palette.shadows("ha-card-box-shadow", isDark: false) == [])
    }

    @Test func aModeSetsItsOwnOverWhatTheThemeSetsForBoth() {
        let palette = Self.palette(
            ["ha-card-border-radius": "20px", "ha-card-box-shadow": "none"],
            dark: ["ha-card-border-radius": "8px", "ha-card-box-shadow": "0 0 4px #000"]
        )

        #expect(palette.length("ha-card-border-radius", isDark: false) == 20)
        #expect(palette.length("ha-card-border-radius", isDark: true) == 8)
        #expect(palette.shadows("ha-card-box-shadow", isDark: false) == [])
        #expect(palette.shadows("ha-card-box-shadow", isDark: true) == [
            HAThemeShadow(x: 0, y: 0, blur: 4, color: HAThemeRGBA(red: 0, green: 0, blue: 0)),
        ])
    }

    /// What the design system cannot draw is left out, and it keeps its own: a gradient is not a
    /// colour, a unit of the window or a reference to nothing is not a length, and `none` only means "no
    /// shadow" for a shadow.
    @Test func whatCannotBeDrawnIsLeftOut() {
        let palette = Self.palette([
            "ha-card-background": "linear-gradient(#fff, #000)",
            "ha-card-border-radius": "calc(4px + 1vw)",
            "ha-card-border-width": "var(--nowhere)",
            "ha-card-box-shadow": "var(--nowhere)",
            "ha-card-backdrop-filter": "none",
        ])

        #expect(palette.color("ha-card-background", isDark: false) == nil)
        #expect(palette.length("ha-card-border-radius", isDark: false) == nil)
        #expect(palette.length("ha-card-border-width", isDark: false) == nil)
        #expect(palette.shadows("ha-card-box-shadow", isDark: false) == nil)
        #expect(palette.shadows("ha-card-backdrop-filter", isDark: false) == nil)
        #expect(palette.filter("ha-card-backdrop-filter", isDark: false) == HABackdropFilter.none)
    }

    /// Frosted Glass's card and dialog, as its YAML writes them: through variables of its own, and
    /// one of the frontend's.
    @Test func aBackdropFilterIsResolved() {
        let palette = Self.palette([
            "glass-popup-filter": "blur(18px) saturate(1.2)",
            "ha-card-backdrop-filter": "blur(8px) saturate(1.25) contrast(var(--glass-contrast, 1))",
            "ha-dialog-surface-backdrop-filter": "var(--glass-popup-filter) blur(calc(0 * var(--ha-space-1)))",
            "sidebar-backdrop-filter": "url(#glass)",
        ])

        for isDark in [false, true] {
            #expect(
                palette.filter("ha-card-backdrop-filter", isDark: isDark)
                    == HABackdropFilter([.blur(8), .saturate(1.25)])
            )
            #expect(
                palette.filter("ha-dialog-surface-backdrop-filter", isDark: isDark)
                    == HABackdropFilter([.blur(18), .saturate(1.2)])
            )
            #expect(palette.filter("sidebar-backdrop-filter", isDark: isDark) == nil)
        }
    }

    /// The fonts and the scale of a theme, through the frontend's own type scale.
    @Test func theFontsAndTheScaleAreResolved() {
        let palette = Self.palette([
            "text-family": "'Segoe UI', serif",
            "ha-font-family-body": "var(--text-family)",
            "ha-font-weight-normal": "calc(var(--ha-font-weight-light) + 50)",
            "ha-font-weight-bold": "bold",
            "ha-font-size-scale": "1.5",
            "ha-card-header-font-size": "var(--ha-font-size-l)",
            "ha-line-height-normal": "1.4",
        ])

        for metrics in [palette.lightMetrics, palette.darkMetrics] {
            #expect(metrics.fontFamilies == ["ha-font-family-body": ["Segoe UI", "serif"]])
            #expect(metrics.numbers == [
                "ha-font-weight-normal": 350,
                "ha-font-weight-bold": 700,
                "ha-font-size-scale": 1.5,
                "ha-line-height-normal": 1.4,
            ])
            #expect(metrics.lengths == ["ha-card-header-font-size": 24])
        }
    }

    /// A theme may count in the frontend's own radii.
    @Test func aRadiusOfTheFrontendsIsResolved() {
        let palette = Self.palette(["ha-card-border-radius": "var(--ha-border-radius-xl)"])

        #expect(palette.length("ha-card-border-radius", isDark: false) == 16)
    }

    /// Metro's margin around the cards of a masonry view.
    @Test func theSidesOfAMarginAreResolved() {
        let palette = Self.palette(["masonry-view-card-margin": "2px 1px"])

        #expect(palette.lightMetrics.lengths == [
            "masonry-view-card-margin-top": 2,
            "masonry-view-card-margin-right": 1,
            "masonry-view-card-margin-bottom": 2,
            "masonry-view-card-margin-left": 1,
        ])
    }

    /// The frontend's own theme sets none of a card's variables, in either mode, so a card under
    /// it is drawn exactly as without a theme.
    @Test func theDefaultThemeLeavesTheCardAlone() {
        let palette = HAThemePalette(id: "default", light: .light, dark: .dark)

        for isDark in [false, true] {
            #expect(palette.color("ha-card-background", isDark: isDark) == nil)
            #expect(palette.color("ha-card-border-color", isDark: isDark) == nil)
            #expect(palette.length("ha-card-border-radius", isDark: isDark) == nil)
            #expect(palette.length("ha-card-border-width", isDark: isDark) == nil)
            #expect(palette.shadows("ha-card-box-shadow", isDark: isDark) == nil)
            #expect(palette.filter("ha-card-backdrop-filter", isDark: isDark) == nil)
        }
        #expect(palette.lightMetrics == .none)
        #expect(palette.darkMetrics == .none)
    }
}
