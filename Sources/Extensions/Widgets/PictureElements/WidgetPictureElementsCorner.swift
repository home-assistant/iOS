import SwiftUI

/// A corner of the widget, for what belongs to the widget and not to the picture.
enum WidgetPictureElementsCorner: CaseIterable {
    // In the order they are preferred when they have the same room.
    case bottomRight
    case topRight
    case bottomLeft
    case topLeft

    var isRight: Bool {
        self == .bottomRight || self == .topRight
    }

    var isBottom: Bool {
        self == .bottomRight || self == .bottomLeft
    }

    /// The widget is always laid out from the left, like its picture.
    var alignment: Alignment {
        switch self {
        case .bottomRight: .bottomTrailing
        case .topRight: .topTrailing
        case .bottomLeft: .bottomLeading
        case .topLeft: .topLeading
        }
    }
}
