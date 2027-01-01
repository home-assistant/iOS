import Foundation

/// A theme in light mode and in dark mode, every variable of it to be read.
struct DashboardThemePair: Equatable {
    let light: ResolvedTheme
    let dark: ResolvedTheme

    /// The frontend's own.
    static let frontend = DashboardThemePair(light: .light, dark: .dark)

    func theme(isDark: Bool) -> ResolvedTheme {
        isDark ? dark : light
    }
}
