import SwiftUI

public extension DashboardContext {
    /// The palette of the app's theme: the one the user chose, or the server's default for the
    /// mode, with the colours they picked for the frontend's own; red in recovery mode.
    func appThemePalette(settings: ThemeSettings?, isRecoveryMode: Bool) -> HAThemePalette {
        let key =
            "app|\(DashboardThemePalettes.identity(of: self))|\(themesVersion)|\(String(describing: settings))|\(isRecoveryMode)"
        return DashboardThemePalettes.shared.palette(key) {
            DashboardThemePair(
                light: ThemeEngine.appTheme(
                    themes: themes,
                    settings: settings,
                    prefersDark: false,
                    isRecoveryMode: isRecoveryMode
                ),
                dark: ThemeEngine.appTheme(
                    themes: themes,
                    settings: settings,
                    prefersDark: true,
                    isRecoveryMode: isRecoveryMode
                )
            )
        }
    }

    /// The mode the frontend draws in whatever the device's: the one the user chose in their
    /// profile, or the only one a theme has. `nil` follows the device.
    func appColorScheme(settings: ThemeSettings?, isRecoveryMode: Bool) -> ColorScheme? {
        let light = ThemeEngine.appTheme(
            themes: themes,
            settings: settings,
            prefersDark: false,
            isRecoveryMode: isRecoveryMode
        )
        let dark = ThemeEngine.appTheme(
            themes: themes,
            settings: settings,
            prefersDark: true,
            isRecoveryMode: isRecoveryMode
        )
        guard light.isDark == dark.isDark else {
            return nil
        }
        return light.isDark ? .dark : .light
    }

    /// The palette of a theme a view, a section or a card names, in either mode. `nil` for no
    /// name, which leaves what is around it.
    internal func themePalette(named name: String?) -> HAThemePalette? {
        guard let name, !name.isEmpty else {
            return nil
        }
        let key = "named|\(DashboardThemePalettes.identity(of: self))|\(themesVersion)|\(name)"
        return DashboardThemePalettes.shared.palette(key) {
            DashboardThemePair(
                light: ThemeEngine.resolve(themes: themes, themeName: name, isDark: false),
                dark: ThemeEngine.resolve(themes: themes, themeName: name, isDark: true)
            )
        }
    }
}

extension HAThemePalette {
    /// Every colour variable a resolved theme has, by name: the frontend's defaults and whatever
    /// the theme adds. With them, the lengths and shadows the theme sets, for the surfaces whose
    /// shape the frontend lets a theme change (a card's radius, border and shadow).
    init(id: String, light: ResolvedTheme, dark: ResolvedTheme) {
        func colors(_ theme: ResolvedTheme) -> [String: HAThemeRGBA] {
            var names = Set(FrontendThemeDefaults.light.keys).union(theme.rules.keys)
            if theme.isDark {
                names.formUnion(FrontendThemeDefaults.dark.keys)
            }
            var result: [String: HAThemeRGBA] = [:]
            for name in names {
                if let color = theme.color(of: name) {
                    result[name] = HAThemeRGBA(color)
                }
            }
            return result
        }
        /// What of it is the theme's doing: other than the frontend has it in the same mode.
        func own(_ colors: [String: HAThemeRGBA], of theme: ResolvedTheme) -> Set<String> {
            let defaults: ResolvedTheme = theme.isDark ? .dark : .light
            return Set(colors.filter { name, color in
                defaults.color(of: name).map(HAThemeRGBA.init) != color
            }.keys)
        }
        let lightColors = colors(light)
        let darkColors = colors(dark)
        self.init(
            id: id,
            light: lightColors,
            dark: darkColors,
            lightMetrics: HAThemeMetrics(light),
            darkMetrics: HAThemeMetrics(dark),
            lightOwn: own(lightColors, of: light),
            darkOwn: own(darkColors, of: dark)
        )
    }
}

public extension View {
    /// Draws what is under it in the theme it names, when it names one.
    func dashboardTheme(_ name: String?) -> some View {
        modifier(DashboardThemeModifier(name: name))
    }
}

/// Puts a named theme's palette in the environment, in place of the one around it.
///
/// It reaches what UIKit draws under it, as a trait. SwiftUI's own drawing does not pass that
/// trait to the colours it resolves, so a view's, section's or card's own theme does not show
/// there yet: those colours follow the app's theme (``HAThemeStore``).
private struct DashboardThemeModifier: ViewModifier {
    @EnvironmentObject private var context: DashboardContext
    let name: String?

    func body(content: Content) -> some View {
        if let palette = context.themePalette(named: name) {
            content.environment(\.haThemePalette, palette)
        } else {
            content
        }
    }
}
