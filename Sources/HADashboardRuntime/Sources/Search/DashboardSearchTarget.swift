import Foundation

/// Where a search result leads.
public enum DashboardSearchTarget: Hashable, Sendable {
    case entity(String)
    case device(String)
    case area(String)
    /// A page by its address on the server.
    case page(String)
    /// An entry of the settings, by an id whoever lists the settings knows it by.
    case setting(String)
}
