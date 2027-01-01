#if os(tvOS)
import CoreGraphics

/// The sizes a dashboard is laid out with on a television, in points of a 1920 × 1080 screen.
enum TVDashboardMetrics {
    /// How many columns a row of cards has: two sections of the frontend's grid side by side, so a
    /// tile, which is half a section wide, is a quarter of the screen.
    static let columns = 24
    /// A section's own grid, which a card's `grid_options` count in.
    static let sectionColumns = 12
    /// How wide a view a `screen` condition is told it is in: the most columns a dashboard has.
    static let viewColumns = 4
    /// What a television may cut off at the sides.
    static let horizontalMargin: CGFloat = 80
    static let verticalMargin: CGFloat = 60
    /// Room for the focused card to grow without touching the next.
    static let cardSpacing: CGFloat = 28
    static let sectionSpacing: CGFloat = 48
    /// The height of one row of the grid: a tile with a line of state under its name.
    static let rowHeight: CGFloat = 116
    static let cornerRadius: CGFloat = 24
    static let cardPadding: CGFloat = 24
    static let iconSize: CGFloat = 44
    static let iconCircle: CGFloat = 68
    static let focusedScale: CGFloat = 1.06
    /// The same for a card with a border, which is mostly a large one.
    static let borderedScale: CGFloat = 1.03
    static let borderWidth: CGFloat = 5
    /// The tallest a picture is drawn, so that all of it is on the screen at once.
    static let maximumPictureHeight: CGFloat = 860
    /// How many points of the television a CSS pixel is: what a browser draws in 56 is a row of 116.
    static let pointsPerPixel: CGFloat = 2

    /// The height of a card that asks for a number of rows, the gaps between them included.
    static func height(rows: Int) -> CGFloat {
        CGFloat(rows) * rowHeight + CGFloat(max(rows - 1, 0)) * cardSpacing
    }
}
#endif
