import Foundation

/// The categories of the server's translations (`frontend/get_translations`) the native
/// dashboards and settings read: what entities, domains and integrations are called, the issues,
/// the words of the config, options, subentry and repair flows and their selectors, what the
/// automation and script editors and the traces call the actions and the integrations' own
/// triggers and conditions, what a device's automations are called, and what is said of the
/// credentials an integration needs, of setting up multi-factor authentication, and of the
/// settings of an integration's own panel.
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
    case deviceAutomation = "device_automation"
    case applicationCredentials = "application_credentials"
    case mfaSetup = "mfa_setup"
    case configPanel = "config_panel"
    case integrationCategory = "integration_category"
    case integrationConnectivity = "integration_connectivity"
    case exceptions
}
