import Shared

/// Whether the app is light or dark, as chosen in its settings.
enum TVAppearance: String, CaseIterable {
    /// As the Apple TV is.
    case auto
    case light
    case dark

    /// Where the choice is kept.
    static let key = "appearance"

    /// - Parameter isSystemDark: whether the Apple TV itself is dark.
    func isDark(isSystemDark: Bool) -> Bool {
        switch self {
        case .auto: isSystemDark
        case .light: false
        case .dark: true
        }
    }

    /// The one after it, round and round: what selecting the setting goes to.
    var next: TVAppearance {
        let all = Self.allCases
        let index = all.firstIndex(of: self) ?? 0
        return all[(index + 1) % all.count]
    }

    var title: String {
        switch self {
        case .auto: L10n.TvApp.Settings.Appearance.auto
        case .light: L10n.TvApp.Settings.Appearance.light
        case .dark: L10n.TvApp.Settings.Appearance.dark
        }
    }
}
