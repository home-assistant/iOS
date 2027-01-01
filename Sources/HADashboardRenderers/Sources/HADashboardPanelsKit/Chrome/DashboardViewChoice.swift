import HADashboardUIKit

/// One of the views a screen goes between in its view picker: a view of a dashboard, or of the
/// energy dashboard.
public struct DashboardViewChoice: Identifiable, Equatable {
    public let id: String
    /// What it is called. Without one, it goes by its `id`.
    public let title: String?
    /// Its Material Design icon, as the server names it (`mdi:…`).
    public let icon: String?

    public init(id: String, title: String?, icon: String? = nil) {
        self.id = id
        self.title = title
        self.icon = icon
    }

    public init(_ view: HADashboardView) {
        self.init(id: view.id, title: view.title, icon: view.icon)
    }
}
