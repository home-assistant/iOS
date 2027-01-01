import CoreGraphics
import HADesignSystemKit

/// The room around the cards of a masonry view: the frontend's defaults, or what a theme sets as
/// its `--masonry-view-card-margin`.
///
/// The margins of two cards one under the other overlap, as CSS has them, and those of two columns
/// add up.
struct HADashboardMasonryMetrics: Equatable {
    /// Between two cards of a column.
    let cardSpacing: CGFloat
    /// Between two columns.
    let columnSpacing: CGFloat
    let top: CGFloat
    let leading: CGFloat
    let bottom: CGFloat
    let trailing: CGFloat
    /// The widest a column's cards are.
    let maximumColumnWidth: CGFloat

    /// The view's own margin, around the cards' margins.
    private static let viewMargin = 4.0
    /// Up to this width the frontend leaves the cards' side margins out, whatever a theme sets. The
    /// app keeps its own margin there.
    private static let narrowWidth: CGFloat = 500

    init(palette: HAThemePalette?, isDark: Bool, width: CGFloat) {
        let variable = "masonry-view-card-margin"
        func margin(_ edge: String, default standard: Double) -> Double {
            let length = palette?.length("\(variable)-\(edge)", isDark: isDark)
                ?? palette?.length(variable, isDark: isDark)
            return max(0, length ?? standard)
        }
        let isNarrow = width <= Self.narrowWidth
        let top = margin("top", default: 4)
        let bottom = margin("bottom", default: 8)
        let left = isNarrow ? 4 : margin("left", default: 4)
        let right = isNarrow ? 4 : margin("right", default: 4)
        self.cardSpacing = max(top, bottom)
        self.columnSpacing = left + right
        self.top = Self.viewMargin + top
        self.leading = Self.viewMargin + left
        self.bottom = bottom
        self.trailing = Self.viewMargin + right
        self.maximumColumnWidth = HADashboardMasonry.maximumColumnWidth(width: width) - left - right
    }
}
