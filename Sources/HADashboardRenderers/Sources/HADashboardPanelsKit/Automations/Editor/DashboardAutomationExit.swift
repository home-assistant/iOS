import Foundation

/// Where the user is going from an editor with changes that are not saved, while it asks what to
/// do with them.
enum DashboardAutomationExit: String {
    /// Back to the page the editor was opened from.
    case leave
    /// To the frontend's own editor of the same automation.
    case webEditor
}
