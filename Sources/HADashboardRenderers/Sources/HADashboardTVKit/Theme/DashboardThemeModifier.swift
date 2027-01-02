#if os(tvOS)
import SwiftUI

/// Draws its content in the theme a view, section or card names, when it names one the server has.
struct DashboardThemeModifier: ViewModifier {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var current

    let name: String?

    func body(content: Content) -> some View {
        content.environment(\.dashboardTheme, theme)
    }

    private var theme: ResolvedTheme {
        guard let name, name == DashboardThemes.defaultName || context.themes.themes[name] != nil else {
            return current
        }
        return ThemeEngine.resolve(themes: context.themes, themeName: name, isDark: current.isDark).onTelevision
    }
}

extension View {
    func dashboardTheme(named name: String?) -> some View {
        modifier(DashboardThemeModifier(name: name))
    }
}
#endif
