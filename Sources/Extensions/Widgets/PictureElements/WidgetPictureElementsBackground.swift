import AppIntents
import SwiftUI

/// What the widget shows where its picture does not reach: a picture is rarely the shape of the widget.
enum WidgetPictureElementsBackground: String, Codable, Sendable, AppEnum {
    /// The colors the picture has along its edges, so that it goes on to the edge of the widget.
    case picture
    case black
    case white

    static let typeDisplayRepresentation = TypeDisplayRepresentation(
        name: .init("widgets.picture_elements.parameter.background", defaultValue: "Background")
    )
    static var caseDisplayRepresentations: [WidgetPictureElementsBackground: DisplayRepresentation] = [
        .picture: DisplayRepresentation(
            title: .init("widgets.picture_elements.background.picture", defaultValue: "From the picture")
        ),
        .black: DisplayRepresentation(
            title: .init("widgets.picture_elements.background.black", defaultValue: "Black")
        ),
        .white: DisplayRepresentation(
            title: .init("widgets.picture_elements.background.white", defaultValue: "White")
        ),
    ]

    /// What is behind everything else. A picture that is see-through at its edges has no colors to
    /// go on with, and shows this.
    var color: Color {
        switch self {
        case .picture, .black: .black
        case .white: .white
        }
    }
}
