import Foundation
import Shared

/// Where a dashboard with several views lets the user go between them. One of the alternatives
/// the Native Home experiment is trying, chosen in its configuration.
enum NativeHomeViewPickerStyle: String, CaseIterable, Identifiable {
    /// The screen's title opens a menu of the views.
    case titleMenu
    /// A segmented control under the navigation bar.
    case topSegmented
    /// A segmented control in a bar at the bottom of the screen.
    case bottomSegmented
    /// A pill at the bottom of the screen that opens a menu of the views.
    case bottomMenu

    var id: String { rawValue }

    var title: String {
        switch self {
        case .titleMenu: return L10n.NativeHome.Configuration.ViewPicker.titleMenu
        case .topSegmented: return L10n.NativeHome.Configuration.ViewPicker.topSegmented
        case .bottomSegmented: return L10n.NativeHome.Configuration.ViewPicker.bottomSegmented
        case .bottomMenu: return L10n.NativeHome.Configuration.ViewPicker.bottomMenu
        }
    }
}
