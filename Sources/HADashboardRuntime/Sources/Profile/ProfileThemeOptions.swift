import Foundation

/// What the profile's theme row offers (`ha-theme-settings`): the themes to pick from, and
/// whether the mode and the colours of the frontend's own theme can be chosen for the one picked.
public struct ProfileThemeOptions: Equatable, Sendable {
    /// The server's themes by name, in alphabetical order whatever their case. The frontend's own
    /// is offered before them, as "Home Assistant".
    public let names: [String]
    /// The theme chosen; `nil` for the server's default.
    public let selection: String?
    public let mode: ProfileThemeMode
    /// Whether light, dark or automatic can be chosen for the theme that is drawn.
    public let showsMode: Bool
    /// Whether the theme that is drawn is the frontend's own, whose colours can be chosen.
    public let showsColors: Bool
    public let primaryColor: ThemeColor
    public let accentColor: ThemeColor
    /// Whether a colour was chosen, which can be reset.
    public let hasChosenColors: Bool

    /// - Parameters:
    ///   - themes: the server's themes.
    ///   - saved: what the user's `theme` data holds, `nil` for nothing.
    ///   - isDark: whether the pages are drawn dark now, which decides the default theme drawn.
    ///   - language: the language the names are sorted in.
    public init(themes: DashboardThemes, saved: HADashboardValue?, isDark: Bool, language: String) {
        let locale = Locale(identifier: language)
        self.names = themes.themes.keys.sorted {
            $0.compare($1, options: .caseInsensitive, locale: locale) == .orderedAscending
        }
        let theme = saved?["theme"]?.stringValue
        self.selection = theme?.isEmpty == false ? theme : nil
        self.mode = ProfileThemeMode(dark: saved?["dark"]?.boolValue)
        // The theme drawn: the one chosen, or the server's default for the mode the page is in.
        let drawn = selection ?? (isDark ? themes.defaultDarkTheme ?? themes.defaultTheme : themes.defaultTheme)
        let isUseDefault = theme == ""
        let hasModes = themes.themes[drawn].map { $0.light != nil && $0.dark != nil } ?? false
        self.showsColors = drawn == DashboardThemes.defaultName
        self.showsMode = showsColors || (isUseDefault && themes.defaultDarkTheme != nil) || hasModes
        let primary = saved?["primaryColor"]?.stringValue
        let accent = saved?["accentColor"]?.stringValue
        self.primaryColor = primary.flatMap(ThemeColor.init(css:)) ?? Self.defaultPrimaryColor
        self.accentColor = accent.flatMap(ThemeColor.init(css:)) ?? Self.defaultAccentColor
        self.hasChosenColors = primary?.isEmpty == false || accent?.isEmpty == false
    }

    /// Whether the server has any theme to pick, without which the frontend disables the picker.
    public var hasThemes: Bool {
        !names.isEmpty
    }

    /// The frontend's own primary colour, `--primary-color` of its default theme.
    public static let defaultPrimaryColor = ThemeColor(red: 0, green: 154, blue: 199)
    /// The frontend's own accent colour.
    public static let defaultAccentColor = ThemeColor(red: 255, green: 152, blue: 0)
}
