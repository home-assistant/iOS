import Foundation
import Shared

/// What the native dashboards offer a way to that has no native version yet: asking for one is
/// answered by saying so, by its name here.
enum NativeHomeUnavailableFeature: String, CaseIterable {
    /// The page of one device, with its entities and what it is part of.
    case devicePage = "device_page"
    /// Editing a dashboard or one of its views.
    case editDashboard = "edit_dashboard"

    /// What it is called in the sentence that says it is not available.
    var name: String {
        switch self {
        case .devicePage: L10n.NativeHome.Unavailable.devicePage
        case .editDashboard: L10n.NativeHome.Unavailable.editDashboard
        }
    }
}
