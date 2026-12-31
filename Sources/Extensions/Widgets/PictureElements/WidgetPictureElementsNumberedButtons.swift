import CoreGraphics

/// The other way to lay the widget out: the picture against an edge, with a number on each of its
/// icons, and a button for each number in the room the picture leaves.
struct WidgetPictureElementsNumberedButtons: Equatable {
    /// The picture, against the top or the left of the widget.
    let geometry: WidgetPictureElementsGeometry
    /// The frame of each button, in the order of the numbers.
    let frames: [CGRect]
}
