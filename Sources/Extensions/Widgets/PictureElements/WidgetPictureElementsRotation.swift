import AppIntents
import CoreGraphics

/// Which way up the picture is shown. A wide picture turned on its side fills a tall widget.
enum WidgetPictureElementsRotation: String, Codable, Sendable, AppEnum {
    case none
    /// A quarter turn against the clock: the left of the picture is at the bottom.
    case left
    /// A quarter turn with the clock: the left of the picture is at the top.
    case right

    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: .init("widgets.picture_elements.parameter.rotation", defaultValue: "Rotation")
    )
    static var caseDisplayRepresentations: [WidgetPictureElementsRotation: DisplayRepresentation] = [
        .none: DisplayRepresentation(
            title: .init("widgets.picture_elements.rotation.none", defaultValue: "None")
        ),
        .left: DisplayRepresentation(
            title: .init("widgets.picture_elements.rotation.left", defaultValue: "Turned left")
        ),
        .right: DisplayRepresentation(
            title: .init("widgets.picture_elements.rotation.right", defaultValue: "Turned right")
        ),
    ]

    /// Where a place on the picture is once the picture is turned, both in fractions of the picture.
    func turned(_ position: CGPoint) -> CGPoint {
        switch self {
        case .none: position
        case .left: CGPoint(x: position.y, y: 1 - position.x)
        case .right: CGPoint(x: 1 - position.y, y: position.x)
        }
    }
}
