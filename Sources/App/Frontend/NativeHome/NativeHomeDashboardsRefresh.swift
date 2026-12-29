import Foundation

/// What the app holds a copy of that a change made from the dashboards' pages makes stale.
enum NativeHomeDashboardsRefresh: Equatable {
    /// The panels and dashboards, the sidebar's order and the page that is opened on.
    case panels
    /// What the energy dashboard reads.
    case energy
    /// One dashboard's configuration: the overview's when it has no address.
    case dashboard(urlPath: String?)
}
