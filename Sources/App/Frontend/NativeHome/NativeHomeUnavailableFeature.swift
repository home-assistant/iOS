import Foundation
import Shared

/// What the native dashboards offer a way to that has no native version yet: asking for one is
/// answered by saying so, by its name here.
enum NativeHomeUnavailableFeature: String, CaseIterable {
    /// Searching the server's entities, devices, areas and pages.
    case search
    /// Editing a dashboard or one of its views.
    case editDashboard = "edit_dashboard"

    /// What it is called in the sentence that says it is not available.
    var name: String {
        switch self {
        case .search: L10n.NativeHome.Unavailable.search
        case .editDashboard: L10n.NativeHome.Unavailable.editDashboard
        }
    }
}
