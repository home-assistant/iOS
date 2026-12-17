import Foundation

/// What holding a card does. A hold the card's configuration gives something to do is the
/// configuration's: the frontend's `hold_action` replaces anything the app would offer on its
/// own, `none` included.
enum DashboardHold: Equatable {
    /// Runs the action the configuration names.
    case action(HADashboardAction)
    /// The app's own menu of what the card can do, for a card whose configuration says nothing
    /// about holding it.
    case menu
    /// Nothing: the configuration says so, or a hold on the card belongs to its controls.
    case nothing

    /// - Parameters:
    ///   - configured: the card's `hold_action`, `nil` when it has none.
    ///   - hasFeatures: whether the card has controls under it, where a hold starts a drag.
    init(configured: HADashboardAction?, hasFeatures: Bool) {
        if let configured {
            self = configured.isActionable ? .action(configured) : .nothing
        } else {
            self = hasFeatures ? .nothing : .menu
        }
    }
}
