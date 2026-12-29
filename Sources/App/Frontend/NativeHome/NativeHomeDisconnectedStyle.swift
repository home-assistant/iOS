import Foundation
import Shared

/// Where the app's own pages say the server is out of reach. One of the alternatives the Native
/// Home experiment is trying, chosen in its configuration.
enum NativeHomeDisconnectedStyle: String, CaseIterable, Identifiable {
    /// A bar over the tab bar, as a player's controls are.
    case bottomAccessory
    /// A line under the page's title.
    case subtitle
    /// An icon in the navigation bar, which opens a note with a way to reach for the server.
    case barButton
    /// A strip above the pages and their bars.
    case banner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bottomAccessory: return L10n.NativeHome.Configuration.Disconnected.bottomAccessory
        case .subtitle: return L10n.NativeHome.Configuration.Disconnected.subtitle
        case .barButton: return L10n.NativeHome.Configuration.Disconnected.barButton
        case .banner: return L10n.NativeHome.Configuration.Disconnected.banner
        }
    }
}
