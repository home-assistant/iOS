#if os(watchOS)
import SwiftUI

/// The measures of a dashboard on a watch.
enum WatchDashboardMetrics {
    /// What a view's conditions are told about its width: a watch is narrower than any browser.
    static let viewColumns = 1
    /// The columns of the grid: a tile is as wide as the screen, or half of it.
    static let columns = 2
    static let cardSpacing: CGFloat = 6
    static let sectionSpacing: CGFloat = 14
    static let cornerRadius: CGFloat = 16
    static let iconSize: CGFloat = 22
    static let iconCircleSize: CGFloat = 36
    /// How tall a tile as wide as the screen is at least.
    static let tileHeight: CGFloat = 52
    /// The same for one half as wide.
    static let compactTileHeight: CGFloat = 76
}
#endif
