import CoreGraphics
import Foundation
import Shared

/// An icon on the picture and what tapping it does.
struct WidgetPictureElementsControl: Codable, Equatable, Identifiable {
    var id: String
    var entityId: String
    var name: String?
    var icon: String?
    /// Icon center, as fractions of the picture.
    var position: CGPoint
    var action: WidgetPictureElementsControlAction

    /// Only lights and switches toggle in the widget: a stray tap must not unlock a door or open
    /// a garage. Everything else opens the app.
    var togglesInPlace: Bool {
        guard action == .toggle else { return false }
        switch Domain(entityId: entityId) {
        case .light, .switch:
            return true
        default:
            return false
        }
    }
}
