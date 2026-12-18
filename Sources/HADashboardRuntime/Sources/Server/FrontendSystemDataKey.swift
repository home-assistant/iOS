import Foundation

/// The keys the frontend saves a user's settings for the built-in dashboards under: their
/// favorites, hidden entities and shortcuts. Each summary panel has one, named after the panel.
public enum FrontendSystemDataKey: String, CaseIterable, Sendable {
    case home
    case security
    case maintenance
    case climate
    case light
}
