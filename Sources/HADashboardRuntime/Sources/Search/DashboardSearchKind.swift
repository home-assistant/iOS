import Foundation

/// What a search result is, which is also the section it is listed under: the sections of the
/// frontend's quick bar (`ha-quick-bar`), in its order, with the settings beside the pages.
public enum DashboardSearchKind: String, CaseIterable, Sendable {
    /// A page of the server's sidebar: a dashboard, the map, energy…
    case page
    /// An entry of the settings: one of Home Assistant's pages, or one of the app's own.
    case setting
    case entity
    case device
    case area
}
