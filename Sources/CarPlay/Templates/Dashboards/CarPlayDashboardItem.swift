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
        /// Opens the entity's own controls (a thermostat, a vacuum).
        case controls
        /// Plays the camera.
        case camera(CarPlayCamera)
        /// Does what the entity is for: toggles a light, opens a cover, runs a scene.
        case mainAction
        /// Toggles the entity or performs an action, as the card is configured, asking first when it says so.
        case action(HADashboardAction)
    }

    /// Unique on its page, and the same after the page is generated again.
    let id: String
    let entityId: String?
    let icon: MaterialDesignIcons
    let color: UIColor
    let title: String
    let subtitle: String?
    let selection: Selection

    /// Whether selecting it opens another screen, which CarPlay hints at with a chevron.
    var opensScreen: Bool {
        switch selection {
        case .page, .controls: true
        case .none, .camera, .mainAction, .action: false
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

    func replacingSubtitle(_ subtitle: String) -> CarPlayDashboardItem {
        CarPlayDashboardItem(
            id: id,
            entityId: entityId,
            icon: icon,
            color: color,
            title: title,
            subtitle: subtitle,
            selection: selection
        )
    }
}
