import Foundation

/// The theme a user chose in their profile, as the frontend saves it under the `theme` key of
/// their data: a theme's name, light, dark or automatic, and for the frontend's own theme the
/// colours they picked.
public struct ThemeSettings: Equatable, Sendable {
    /// `nil` for the server's default.
    public var theme: String?
    /// `nil` follows the device.
    public var dark: Bool?
    public var primaryColor: String?
    public var accentColor: String?

    public init(theme: String? = nil, dark: Bool? = nil, primaryColor: String? = nil, accentColor: String? = nil) {
        self.theme = theme
        self.dark = dark
        self.primaryColor = primaryColor
        self.accentColor = accentColor
    }

    /// Reads what the frontend saved. An empty theme name is none.
    public init(value: HADashboardValue?) {
        let name = value?["theme"]?.stringValue
        self.init(
            theme: name?.isEmpty == true ? nil : name,
            dark: value?["dark"]?.boolValue,
            primaryColor: value?["primaryColor"]?.stringValue,
            accentColor: value?["accentColor"]?.stringValue
        )
    }
}
