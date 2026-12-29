import HADashboardPanelsKit
import Shared

extension DashboardsStrings {
    /// The dashboards' pages' words in the user's language, from the app's translations.
    static var app: DashboardsStrings {
        var strings = DashboardsStrings()
        strings.common = .app
        strings.management = .app
        strings.myLinks = .app
        strings.energy = .app
        strings.profile = .app
        return strings
    }
}
