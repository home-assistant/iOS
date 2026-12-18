import Foundation

/// Which theme applies and what it sets: the frontend's `themes-mixin` (`_applyTheme`) and
/// `applyThemesOnElement`, without an element.
public enum ThemeEngine {
    /// The theme the whole app is drawn in.
    ///
    /// - Parameters:
    ///   - settings: what the user chose in their profile; `nil` when they never chose.
    ///   - prefersDark: whether the device is in dark mode, which "automatic" follows.
    ///   - isRecoveryMode: a server in recovery mode is drawn in its own red, whatever was chosen.
    public static func appTheme(
        themes: DashboardThemes,
        settings: ThemeSettings?,
        prefersDark: Bool,
        isRecoveryMode: Bool = false
    ) -> ResolvedTheme {
        var settings = settings ?? ThemeSettings()
        if isRecoveryMode {
            settings.theme = DashboardThemes.defaultName
            settings.primaryColor = "#db4437"
            settings.accentColor = "#ffca28"
        }
        var isDark = settings.dark ?? prefersDark
        let name = settings.theme
            ?? (isDark ? themes.defaultDarkTheme : nil)
            ?? themes.defaultTheme
        // A theme with no dark mode is light, and one with only a dark mode is dark.
        if let theme = themes.themes[name] {
            if theme.dark == nil {
                isDark = false
            } else if theme.light == nil {
                isDark = true
            }
        }
        return resolve(themes: themes, themeName: name, settings: settings, isDark: isDark)
    }

    /// A theme as it applies where it is set: the whole app, or a view or card whose `theme:`
    /// names one, in the app's mode.
    public static func resolve(
        themes: DashboardThemes,
        themeName: String,
        settings: ThemeSettings? = nil,
        isDark: Bool
    ) -> ResolvedTheme {
        var rules: [String: String] = isDark ? FrontendThemeDefaults.dark : [:]
        if themeName == DashboardThemes.defaultName {
            rules.merge(defaultThemeRules(settings: settings, isDark: isDark)) { _, new in new }
        } else if let theme = themes.themes[themeName] {
            rules.merge(theme.variables) { _, new in new }
            if let mode = isDark ? theme.dark : theme.light {
                rules.merge(mode) { _, new in new }
            }
        }
        return ResolvedTheme(name: themeName, isDark: isDark, rules: withRGBVariables(rules))
    }

    /// What the frontend's own theme sets for the colours a user picked.
    private static func defaultThemeRules(settings: ThemeSettings?, isDark: Bool) -> [String: String] {
        var rules: [String: String] = [:]
        if let primaryHex = settings?.primaryColor, let primary = ThemeColor(css: primaryHex) {
            if isDark {
                rules["app-header-background-color"] = blend(primary, ThemeColor(red: 0x12, green: 0x12, blue: 0x12), 8)
                    .hex
            }
            let lab = ThemeColorMath.lab(primary)
            let lightPrimary = ThemeColorMath.color(ThemeColorMath.brighten(lab))
            rules["primary-color"] = primaryHex
            rules.merge(ThemeColorMath.palette(of: primary, label: "primary")) { _, new in new }
            rules["light-primary-color"] = lightPrimary.hex
            rules["dark-primary-color"] = ThemeColorMath.color(ThemeColorMath.darken(lab)).hex
            rules["darker-primary-color"] = ThemeColorMath.color(ThemeColorMath.darken(lab, by: 2)).hex
            rules["text-primary-color"] = textColor(on: primary)
            rules["text-light-primary-color"] = textColor(on: lightPrimary)
            rules["state-icon-color"] = rules["dark-primary-color"]
        }
        if let accentHex = settings?.accentColor, let accent = ThemeColor(css: accentHex) {
            rules["accent-color"] = accentHex
            rules["text-accent-color"] = textColor(on: accent)
        }
        return rules
    }

    /// White on a colour too dark for the frontend's dark text, its dark text otherwise.
    private static func textColor(on color: ThemeColor) -> String {
        ThemeColorMath.contrast(color, ThemeColor(red: 33, green: 33, blue: 33)) < 6 ? "#fff" : "#212121"
    }

    /// `hexBlend`: `blend` percent of the first colour over the second.
    private static func blend(_ first: ThemeColor, _ second: ThemeColor, _ blend: Double) -> ThemeColor {
        func mix(_ one: Double, _ two: Double) -> Double {
            (two + (one - two) * (blend / 100)).rounded(.down)
        }
        return ThemeColor(
            red: mix(first.red, second.red),
            green: mix(first.green, second.green),
            blue: mix(first.blue, second.blue)
        )
    }

    /// `processTheme`: each hex colour the theme sets gets its `rgb-` twin, unless the theme
    /// sets that too.
    private static func withRGBVariables(_ rules: [String: String]) -> [String: String] {
        var result = rules
        for (name, value) in rules where value.hasPrefix("#") && rules["rgb-\(name)"] == nil {
            if let color = ThemeColor(css: value) {
                result["rgb-\(name)"] = color.rgbTriplet
            }
        }
        return result
    }
}
