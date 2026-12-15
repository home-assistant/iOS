import SwiftUI

/// How a dashboard view of sections divides the width it is given into columns. The arithmetic of
/// the frontend's `hui-sections-view`, kept apart from the drawing so it can be tested on its own.
public struct HADashboardColumns: Equatable, Sendable {
    /// How many columns of sections fit, capped at what the view allows. This is the number a
    /// `view_columns` visibility condition is checked against.
    public let available: Int
    /// The gap between two columns, and the margin either side of the view.
    public let spacing: CGFloat

    /// `--column-min-width`: a column narrower than this is not worth having.
    public static var minimumColumnWidth: CGFloat { 320 }
    /// `--column-max-width`: a column never grows past this; the view centers instead.
    public static var maximumColumnWidth: CGFloat { 500 }
    /// `--row-gap`: the space between two rows of sections.
    public static var rowSpacing: CGFloat { DesignSystem.Spaces.three }

    /// Below this width the frontend switches to its narrow gap.
    private static var narrowWidth: CGFloat { 600 }
    private static var narrowSpacing: CGFloat { DesignSystem.Spaces.one }
    private static var regularSpacing: CGFloat { DesignSystem.Spaces.four }

    /// - Parameters:
    ///   - width: The whole width the view has, margins included.
    ///   - maxColumns: The view's `max_columns`.
    public init(width: CGFloat, maxColumns: Int) {
        let spacing = width <= Self.narrowWidth ? Self.narrowSpacing : Self.regularSpacing
        // The margin either side is one gap, so the content is two gaps narrower than the view,
        // and n columns need n - 1 gaps between them.
        let fitting = Int(((width - spacing) / (Self.minimumColumnWidth + spacing)).rounded(.down))
        self.available = min(max(fitting, 1), max(maxColumns, 1))
        self.spacing = spacing
    }

    /// How many columns the view lays out: no more than fit, and no more than its content fills.
    ///
    /// - Parameters:
    ///   - sectionColumns: The widest row its sections would make, the sum of their spans capped
    ///     by ``available``.
    ///   - hasSidebar: Whether the view shows its sidebar, which takes a column of its own.
    public func count(sectionColumns: Int, hasSidebar: Bool) -> Int {
        max(1, min(available, sectionColumns + (hasSidebar ? 1 : 0)))
    }

    /// The most the content of a view with `count` columns grows to before it centers.
    public func maximumContentWidth(count: Int) -> CGFloat {
        CGFloat(count) * Self.maximumColumnWidth + CGFloat(count - 1) * spacing
    }
}
