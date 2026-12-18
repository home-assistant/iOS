import SwiftUI

public extension DashboardContext {
    /// The palette of the app's theme: the one the user chose, or the server's default for the
    /// mode, with the colours they picked for the frontend's own; red in recovery mode.
    func appThemePalette(settings: ThemeSettings?, isRecoveryMode: Bool) -> HAThemePalette {
        let key = "app|\(themesVersion)|\(String(describing: settings))|\(isRecoveryMode)"
        return DashboardThemePalettes.shared.palette(key) {
            HAThemePalette(
                id: key,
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
        let key = "named|\(themesVersion)|\(name)"
        return DashboardThemePalettes.shared.palette(key) {
            HAThemePalette(
                id: key,
                light: ThemeEngine.resolve(themes: themes, themeName: name, isDark: false),
                dark: ThemeEngine.resolve(themes: themes, themeName: name, isDark: true)
            )
        }
    }
}

extension HAThemePalette {
    /// Every colour variable a resolved theme has, by name: the frontend's defaults and whatever
    /// the theme adds.
    init(id: String, light: ResolvedTheme, dark: ResolvedTheme) {
        func colors(_ theme: ResolvedTheme) -> [String: HAThemeRGBA] {
            var names = Set(FrontendThemeDefaults.light.keys).union(theme.rules.keys)
            if theme.isDark {
                names.formUnion(FrontendThemeDefaults.dark.keys)
            }
            var result: [String: HAThemeRGBA] = [:]
            for name in names {
                if let color = theme.color(of: name) {
                    result[name] = HAThemeRGBA(red: color.red, green: color.green, blue: color.blue, alpha: color.alpha)
                }
            }
            return result
        }
        self.init(id: id, light: colors(light), dark: colors(dark))
    }
}

extension View {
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
