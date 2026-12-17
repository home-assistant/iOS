import Foundation

/// What the dashboards offer that has no native version yet. A tap on one of these is handed to
/// whoever shows the dashboard, to be said rather than swapped for something else.
public enum DashboardUnavailableFeature: String, CaseIterable, Sendable {
    /// "Add to…" in an entity's details: a dashboard, an automation, a scene.
    case addTo = "add_to"
    /// The history page, from "Show more" over an entity's history.
    case historyPage = "history_page"
    /// The activity page, from "Show more" over an entity's activity.
    case activityPage = "activity_page"
    /// The keypad of a lock that asks for a code.
    case lockCode = "lock_code"
    /// A media player's media browser.
    case mediaBrowser = "media_browser"
    /// Joining a media player to others.
    case mediaJoin = "media_join"
}
