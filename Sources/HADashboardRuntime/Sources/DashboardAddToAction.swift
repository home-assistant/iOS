import Foundation

/// Something an entity can be added to that is whoever shows the dashboard's own to offer: a
/// widget, a watch, a car screen. An "external" action of the frontend's `ha-more-info-add-to`,
/// which it asks its host app for.
public struct DashboardAddToAction: Identifiable, Equatable {
    /// What names the action to whoever carries it out.
    public let id: String
    public let name: String
    /// A line under the name: why the action cannot be used right now, for one.
    public let details: String?
    /// The action's icon by its Material Design name, `mdi:car`.
    public let icon: String
    public let isEnabled: Bool

    public init(id: String, name: String, details: String? = nil, icon: String, isEnabled: Bool = true) {
        self.id = id
        self.name = name
        self.details = details
        self.icon = icon
        self.isEnabled = isEnabled
    }
}
