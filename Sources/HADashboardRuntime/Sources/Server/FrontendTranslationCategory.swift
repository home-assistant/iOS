import Foundation

/// The kinds of translations the server keeps for its integrations that the dashboards read.
public enum FrontendTranslationCategory: String, CaseIterable, Sendable {
    /// What an integration calls the states and attributes of its own entities.
    case entity
    /// What a domain calls its states and attributes, by device class.
    case entityComponent = "entity_component"
    /// What each integration is called.
    case title
    /// What integrations call the issues they raise, read for the repairs page alone.
    case issues
    /// What integrations call their config flows, read for the devices they discovered.
    case config

    /// What every dashboard reads, with the rest of the server's data.
    public static var dashboardWording: [FrontendTranslationCategory] {
        [.entity, .entityComponent, .title]
    }
}
