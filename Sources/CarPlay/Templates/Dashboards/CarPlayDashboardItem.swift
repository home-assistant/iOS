#if !os(macOS)
import Shared
import UIKit

/// One thing a dashboard page shows in the car: an icon, a title and what is said under it.
///
/// Every card the car can show comes down to one or more of these, whatever it looks like on a
/// phone: CarPlay draws them, not the app.
struct CarPlayDashboardItem: Equatable {
    /// What selecting the item does.
    enum Selection: Equatable {
        /// Nothing: the item only tells something.
        case none
        /// Opens another page.
        case page(CarPlayDashboardPage)
        /// Shows another view of the dashboard in place, by its identifier.
        case view(String)
        /// Opens the entity's own controls (a thermostat, a vacuum).
        case controls
        /// Plays the camera.
        case camera(CarPlayCamera)
        /// Does what the entity is for: toggles a light, opens a cover, runs a scene.
        case mainAction
        /// Performs an action the card is configured with.
        case perform(HADashboardServiceCall)
    }

    /// Unique on its page, and the same after the page is generated again.
    let id: String
    let entityId: String?
    let icon: MaterialDesignIcons
    let color: UIColor
    let title: String
    let subtitle: String?
    let selection: Selection
    /// What to ask before doing it, when the card's configuration says to.
    var question: String?

    /// Whether selecting it opens another screen, which CarPlay hints at with a chevron.
    var opensScreen: Bool {
        switch selection {
        case .page, .controls: true
        case .none, .view, .camera, .mainAction, .perform: false
        }
    }

    /// The same while the item keeps its place and its kind of element.
    var layoutId: String {
        camera == nil ? id : "camera:\(id)"
    }

    /// The camera the item plays, which is shown as a card with a still of it.
    var camera: CarPlayCamera? {
        guard case let .camera(camera) = selection else { return nil }
        return camera
    }

    var tile: CarPlayTile {
        CarPlayTile(
            icon: icon,
            iconColor: color,
            // Only what can be selected has its icon in a circle, as on the phone.
            hasBackground: selection != .none,
            title: title,
            subtitle: subtitle,
            accessorySymbolName: opensScreen ? "chevron.forward" : nil
        )
    }

    func replacingSubtitle(_ subtitle: String) -> CarPlayDashboardItem {
        CarPlayDashboardItem(
            id: id,
            entityId: entityId,
            icon: icon,
            color: color,
            title: title,
            subtitle: subtitle,
            selection: selection,
            question: question
        )
    }
}
#endif
