import Foundation
import HADashboardUIKit

/// What the dashboard's dialog was opened for: a dashboard to change, or a new one with the
/// configuration it starts with and what its kind suggests.
struct DashboardDetailRequest: Identifiable, Equatable {
    let id = UUID()
    /// The dashboard that is changed; `nil` for a new one.
    var dashboard: ManagedDashboard?
    /// What a new dashboard is stored with once it is made.
    var config: HADashboardValue?
    var suggestedTitle: String?
    var suggestedIcon: String?
    /// The address of the dashboard this one is a copy of, whose links to itself are pointed at
    /// the copy.
    var duplicateOf: String?

    init(dashboard: ManagedDashboard) {
        self.dashboard = dashboard
    }

    init(option: NewDashboardOption, config: HADashboardValue, mapTitle: String) {
        self.config = config
        let suggestion = option.suggestion(mapTitle: mapTitle)
        self.suggestedTitle = suggestion.title
        self.suggestedIcon = suggestion.icon
    }

    init(duplicating dashboard: ManagedDashboard, config: HADashboardValue?, title: String) {
        self.config = config
        self.suggestedTitle = title
        self.suggestedIcon = dashboard.icon
        self.duplicateOf = dashboard.urlPath
    }
}
