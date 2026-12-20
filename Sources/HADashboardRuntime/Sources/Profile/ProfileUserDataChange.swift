import Foundation
import HAEntityDisplay

/// One change the profile makes to what the frontend keeps for the user on the server
/// (`frontend/set_user_data`), and the whole value it saves for it, as the frontend saves it.
public enum ProfileUserDataChange: Equatable, Sendable {
    /// The language, or how numbers, times and dates are written, by the field's raw value. The
    /// frontend saves all of `hass.locale` with it.
    case locale(FrontendLocaleKey, String)
    /// A theme by name; `nil` for the server's default (saved as an empty name). The colours
    /// chosen for the frontend's own theme go with the old one.
    case theme(String?)
    case themeMode(ProfileThemeMode)
    /// The primary colour of the frontend's own theme, kept readable as the frontend keeps it.
    case primaryColor(ThemeColor)
    case accentColor(ThemeColor)
    /// Back to the frontend's own colours.
    case resetColors
    /// The dashboard the frontend opens on; `nil` for the system's.
    case defaultPanel(String?)
    case showEntityIdPicker(Bool)

    /// The key the change is saved under.
    public var key: FrontendUserDataKey {
        switch self {
        case .locale: .language
        case .theme, .themeMode, .primaryColor, .accentColor, .resetColors: .theme
        case .defaultPanel, .showEntityIdPicker: .core
        }
    }

    /// The value to save under ``key``: what was saved, with the change.
    ///
    /// - Parameters:
    ///   - saved: what the server holds under the key now, `nil` for nothing.
    ///   - fallbackLanguage: the language the user's formats are saved with when they never chose
    ///     one, the one the pages are written in.
    public func applied(to saved: HADashboardValue?, fallbackLanguage: String) -> HADashboardValue {
        var object = saved?.objectValue ?? [:]
        switch self {
        case let .locale(changed, value):
            // `hass.locale`: every field, the ones never chosen at their defaults.
            var locale: [String: HADashboardValue] = [:]
            for key in FrontendLocaleKey.allCases {
                locale[key.rawValue] = object[key.rawValue]?.stringValue.map(HADashboardValue.string)
                    ?? .string(Self.defaultValue(of: key, fallbackLanguage: fallbackLanguage))
            }
            locale[changed.rawValue] = .string(value)
            return .object(locale)
        case let .theme(name):
            object[ThemeField.theme] = .string(name ?? "")
            object[ThemeField.primaryColor] = nil
            object[ThemeField.accentColor] = nil
        case let .themeMode(mode):
            object[ThemeField.dark] = mode.dark.map(HADashboardValue.bool)
        case let .primaryColor(color):
            object[ThemeField.primaryColor] = .string(color.normalizedLuminance.hex)
        case let .accentColor(color):
            object[ThemeField.accentColor] = .string(color.hex)
        case .resetColors:
            object[ThemeField.primaryColor] = nil
            object[ThemeField.accentColor] = nil
        case let .defaultPanel(urlPath):
            object[CoreField.defaultPanel] = urlPath.map(HADashboardValue.string)
        case let .showEntityIdPicker(isShown):
            object[CoreField.showEntityIdPicker] = .bool(isShown)
        }
        return .object(object)
    }

    /// What a user who never opened their profile has, as the frontend's `connection-mixin.ts`.
    public static func defaultValue(of key: FrontendLocaleKey, fallbackLanguage: String) -> String {
        switch key {
        case .language: fallbackLanguage
        case .numberFormat: FrontendNumberFormat.language.rawValue
        case .timeFormat: FrontendTimeFormat.language.rawValue
        case .dateFormat: FrontendDateFormat.language.rawValue
        case .timeZone: FrontendTimeZone.local.rawValue
        case .firstWeekday: FrontendFirstWeekday.language.rawValue
        }
    }

    /// The fields of the user's `theme` data.
    private enum ThemeField {
        static let theme = "theme"
        static let dark = "dark"
        static let primaryColor = "primaryColor"
        static let accentColor = "accentColor"
    }

    /// The fields of the user's `core` data the profile changes.
    private enum CoreField {
        static let defaultPanel = "default_panel"
        static let showEntityIdPicker = "showEntityIdPicker"
    }
}
