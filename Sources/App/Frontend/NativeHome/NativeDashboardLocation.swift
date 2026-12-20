import Foundation
import Shared

/// Where an address is, when that is somewhere the app can draw natively.
enum NativeDashboardLocation: Hashable {
    /// A view of the built-in home dashboard.
    case home(viewPath: String)
    /// A view of one of the user's own dashboards. `viewPath` is the view's path or its index, and
    /// `nil` for the dashboard's first view.
    case dashboard(urlPath: String, viewPath: String?)
    /// A page that is a web page and stays one: a site the user put in the sidebar, or the
    /// interface of an add-on. It is shown in a web view.
    case web(DashboardWebPanel)
    /// The energy dashboard, which the app draws itself.
    case energy
    /// The map of where people and things are, which the app draws itself.
    case map
    /// The history page, which the app draws itself.
    case history
    /// The logbook page, which the app draws itself.
    case logbook
    /// The to-do lists, which the app draws itself.
    case todo
    /// The calendars, which the app draws itself.
    case calendar
    /// The media browser, which the app draws itself. The player is in the address.
    case mediaBrowser
    /// The user's profile, which the app draws itself. The tab is in the address.
    case profile
}
