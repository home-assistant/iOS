import Foundation

/// The themes a server has, as `frontend/get_themes` answers: each theme's variables, and which
/// themes everyone gets unless they chose one.
public struct DashboardThemes: Equatable, Sendable {
    /// One theme: what it sets in every mode, and what it sets differently in light and dark.
    public struct Theme: Equatable, Sendable {
        /// Variables by name without the leading `--`, as CSS.
        public var variables: [String: String]
        /// `nil` when the theme says nothing of the mode.
        public var light: [String: String]?
        public var dark: [String: String]?

        public init(variables: [String: String], light: [String: String]? = nil, dark: [String: String]? = nil) {
            self.variables = variables
            self.light = light
            self.dark = dark
        }
    }

    public var themes: [String: Theme]
    /// The theme everyone gets, `default` for the frontend's own.
    public var defaultTheme: String
    /// The theme everyone gets in dark mode, when one is set.
    public var defaultDarkTheme: String?

    public init(
        themes: [String: Theme] = [:],
        defaultTheme: String = Self.defaultName,
        defaultDarkTheme: String? = nil
    ) {
        self.themes = themes
        self.defaultTheme = defaultTheme
        self.defaultDarkTheme = defaultDarkTheme
    }

    /// Reads the server's answer.
    public init(value: HADashboardValue) {
        func strings(_ value: HADashboardValue?) -> [String: String]? {
            value?.objectValue?.compactMapValues { value in
                value.stringValue ?? value.doubleValue.map { String(describing: $0) }
            }
        }
        var themes: [String: Theme] = [:]
        for (name, theme) in value["themes"]?.objectValue ?? [:] {
            var variables = strings(theme) ?? [:]
            variables["modes"] = nil
            themes[name] = Theme(
                variables: variables,
                light: strings(theme["modes"]?["light"]),
                dark: strings(theme["modes"]?["dark"])
            )
        }
        self.init(
            themes: themes,
            defaultTheme: value["default_theme"]?.stringValue ?? Self.defaultName,
            defaultDarkTheme: value["default_dark_theme"]?.stringValue
        )
    }

    /// The frontend's own theme, which has no entry among the server's.
    public static let defaultName = "default"
}
