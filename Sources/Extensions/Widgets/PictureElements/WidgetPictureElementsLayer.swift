import CoreGraphics
import Foundation

/// A picture drawn on top of the background, such as the lit version of one room.
struct WidgetPictureElementsLayer: Codable, Equatable {
    /// The entity whose state picks the picture, `nil` for one that never changes.
    var entityId: String?
    /// The picture for each state, `nil` for a state that shows nothing. States that are not listed
    /// use `defaultImagePath`. States are in lowercase, the way the widget reads them.
    var imagePaths: [String: String?]
    var defaultImagePath: String?
    /// The point `anchor` is placed on, in fractions of the background.
    var position: CGPoint
    /// The point of the layer that lands on `position`, in fractions of the layer.
    var anchor: CGPoint
    /// Fraction of the background's width. The height follows from the picture.
    var width: Double
    /// The CSS `mix-blend-mode`, when the element sets one.
    var blendMode: String?
    /// The CSS `opacity`, when the element sets one.
    var opacity: Double?

    func imagePath(state: String?) -> String? {
        guard let state, let path = imagePaths[state] else { return defaultImagePath }
        return path
    }
}
