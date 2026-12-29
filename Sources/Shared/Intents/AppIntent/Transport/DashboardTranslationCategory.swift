import Foundation

/// The categories of the server's translations (`frontend/get_translations`) the native
/// dashboards and settings read: what entities, domains and integrations are called, the issues,
/// the words of the config, options, subentry and repair flows and their selectors, and what the
/// automation and script editors and the traces call the actions and the integrations' own
/// triggers and conditions.
///
/// These are the only categories ``GetFrontendTranslationsAppIntent`` asks for.
public enum DashboardTranslationCategory: String, CaseIterable, Sendable {
    case entity
    case entityComponent = "entity_component"
    case title
    case issues
    case config
    case options
    case configSubentries = "config_subentries"
    case selector
    case services
    case triggers
    case conditions
}
