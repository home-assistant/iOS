import HADashboardUI

/// One of the views a screen goes between in its view picker: a view of a dashboard, or of the
/// energy dashboard.
struct NativeDashboardViewChoice: Identifiable, Equatable {
    let id: String
    /// What it is called. Without one, it goes by its `id`.
    let title: String?
    /// Its Material Design icon, as the server names it (`mdi:…`).
    let icon: String?

    init(id: String, title: String?, icon: String? = nil) {
        self.id = id
        self.title = title
        self.icon = icon
    }

    init(_ view: HADashboardView) {
        self.init(id: view.id, title: view.title, icon: view.icon)
    }
}
