import Foundation
import Shared

/// Every screen the watch home hierarchy can push, registered once at the stack root
/// (`WatchHomeView`) via `navigationDestination(for:)`. Rows navigate by appending one of these
/// to the stack's path through the `watchNavigate` environment action, so pushes work (and
/// animate) identically from the home list, the grid, and inside folders.
enum WatchHomeNavigation: Hashable {
    /// A folder's contents.
    case folder(String)
    /// The watch-compatible entities of one area.
    case areaEntities(areaId: String, serverId: String)
    /// The watch-compatible entities of one device, pushed by tapping a device section header on
    /// the area screen. The name travels along so the screen can title itself without a lookup.
    case deviceEntities(deviceId: String, serverId: String, name: String)
    /// A view of a server's home dashboard: its overview, an area or a summary.
    case homeDashboard(serverId: String, viewPath: String)

    /// Whether the screen draws a header of its own in place of the navigation bar.
    var hasCustomHeader: Bool {
        switch self {
        case .folder, .areaEntities, .deviceEntities:
            return true
        case .homeDashboard:
            return false
        }
    }
}
