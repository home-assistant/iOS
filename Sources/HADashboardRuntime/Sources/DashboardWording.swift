import Foundation

/// How a server and its user want things written: the user's language and formats, the words the
/// server's integrations have for their entities' states, and the server's units and time zone.
///
/// It is what the frontend reads from `hass.locale`, `hass.localize` and `hass.config` to write a
/// state. Whoever hosts a dashboard reads it from the server and hands it over as it came.
public struct DashboardWording: Equatable, Sendable {
    /// What the frontend saved for the user under `language` (`frontend/get_user_data`): their
    /// language and how they want numbers, dates and times written. `nil` when they saved nothing.
    public var userData: HADashboardValue?
    /// The language to write in when the user's profile names none: the app's.
    public var fallbackLanguage: String
    /// The server's translations by key (`frontend/get_translations`, categories `entity` and
    /// `entity_component`), in the user's language.
    public var translations: [String: String]
    /// The server's time zone, as its configuration names it. `nil` uses the device's.
    public var timeZone: String?
    /// The server's units by what they measure (`unit_system` of its configuration).
    public var unitSystem: [String: String]

    public init(
        userData: HADashboardValue? = nil,
        fallbackLanguage: String = "en",
        translations: [String: String] = [:],
        timeZone: String? = nil,
        unitSystem: [String: String] = [:]
    ) {
        self.userData = userData
        self.fallbackLanguage = fallbackLanguage
        self.translations = translations
        self.timeZone = timeZone
        self.unitSystem = unitSystem
    }
}
