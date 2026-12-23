import Foundation
import Shared

/// The server's component icons as they are now, for the dashboards' describer to read each time
/// it is asked for an icon: they arrive after the first dashboard is drawn, and change when the
/// server's integrations do.
final class DashboardComponentIcons {
    var map: EntityComponentIconsMap?
}
