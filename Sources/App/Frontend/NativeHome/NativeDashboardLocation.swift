import Foundation
import Shared

/// Where an address is, when that is somewhere the app can draw natively.
enum NativeDashboardLocation: Hashable {
    /// A view of the built-in home dashboard.
    case home(viewPath: String)
    /// A view of one of the user's own dashboards. `viewPath` is the view's path or its index, and
    /// `nil` for the dashboard's first view.
    case dashboard(urlPath: String, viewPath: String?)
}
