import Foundation

/// Why an automation's or a script's name is being asked: to rename it, or because it is being
/// saved and has none yet. The sheet's button says which.
enum DashboardAutomationNaming: String, Identifiable {
    case renaming
    case saving

    var id: String {
        rawValue
    }
}
