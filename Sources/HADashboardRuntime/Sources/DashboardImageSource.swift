import Foundation

/// A picture a card needs from the server, which only the dashboard's host knows how to fetch.
public enum DashboardImageSource: Hashable {
    /// The current picture of a camera entity.
    case camera(entityId: String)
    /// A path on the server, as an `entity_picture` attribute gives it.
    case serverPath(String)
}
