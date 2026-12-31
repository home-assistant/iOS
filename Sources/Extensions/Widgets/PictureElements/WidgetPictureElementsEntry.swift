import Foundation
import Shared
import UIKit
import WidgetKit

struct WidgetPictureElementsEntry: TimelineEntry {
    var date: Date = Current.date()
    var card: WidgetPictureElementsCardReference?
    /// The dashboard was read, and it no longer has the card.
    var isCardGone = false
    /// The background with the layers of the current states already drawn on it.
    var picture: UIImage?
    /// The colors along the edges of `picture`, for the room of the widget it does not fill.
    var edgeColors: WidgetPictureElementsEdgeColors?
    var background: WidgetPictureElementsBackground = .picture
    var geometry: WidgetPictureElementsGeometry?
    var controls: [WidgetPictureElementsControl] = []
    var states: [String: WidgetEntityState] = [:]
    /// When the server last gave the states. Not `date`: a widget that cannot reach the server is
    /// drawn again with the states it read before. `nil` when the server never gave them.
    var statesDate: Date?
    /// Whether the widget shows `statesDate`, with the control that reads the states again.
    var showLastUpdateTime = false
    /// Whether the icons get numbers, and a button each beside the picture, where the widget has
    /// the room for them.
    var showNumberedButtons = false
}
