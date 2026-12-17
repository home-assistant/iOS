import Foundation

/// What the dashboards offer that has no native version yet. A tap on one of these is handed to
/// whoever shows the dashboard, to be said rather than swapped for something else.
public enum DashboardUnavailableFeature: String, CaseIterable, Sendable {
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
    /// Changing which colours or positions an entity's details keep at hand.
    case favoritesEdit = "favorites_edit"
    /// Taking an entity's favourites back to the ones it comes with.
    case favoritesReset = "favorites_reset"
    /// Giving an entity's favourites to other entities.
    case favoritesCopy = "favorites_copy"
    /// What voice assistants know an entity by, and which of them it is exposed to.
    case voiceAssistants = "voice_assistants"
    /// The labels an entity carries.
    case labels
    /// What one entry of an entity's activity was caused by and changed: the frontend's dialog
    /// behind a row of the activity list.
    case activityEntry = "activity_entry"
    /// Saying which of a vacuum's segments is which area of the home.
    case vacuumAreaMapping = "vacuum_area_mapping"
    /// Filling in what a script asks for before it runs.
    case scriptFields = "script_fields"
}
