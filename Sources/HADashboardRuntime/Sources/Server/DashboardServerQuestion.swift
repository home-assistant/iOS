import Foundation

/// A question the dashboards ask the server, answered as JSON by whoever can reach it: the app
/// through its App Intents, another host its own way.
public enum DashboardServerQuestion: Hashable, Sendable {
    /// What the server runs, its state, units and time zone.
    case config
    /// Who is asking.
    case currentUser
    case areas
    case floors
    case devices
    /// The entity registry, in its compact form.
    case entities
    /// The sidebar's pages.
    case panels
    /// The icons integrations give their entities.
    case entityIcons
    case energyPreferences
    /// The server's themes.
    case themes
    /// The entities the server predicts the user will want at hand.
    case commonControls
    /// The order the user sorted the entities in.
    case entityOrder
    /// What the frontend saved for the user under a key.
    case frontendUserData(FrontendUserDataKey)
    /// What the frontend saved for everyone under a key.
    case frontendSystemData(FrontendSystemDataKey)
    /// The server's translations of one category, in a language.
    case translations(language: String, category: FrontendTranslationCategory)
    /// The server's translations of one category for some integrations only, in a language.
    case integrationTranslations(language: String, category: FrontendTranslationCategory, integrations: [String])
    /// The configuration of one of the user's dashboards; `nil` for the one at `/lovelace`.
    case dashboardConfiguration(urlPath: String?)
    case repairs
}
