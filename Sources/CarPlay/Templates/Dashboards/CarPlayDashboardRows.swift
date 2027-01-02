#if !os(macOS)
/// Divides the items of a section into rows of CarPlay's list.
enum CarPlayDashboardRows {
    /// The tiles of a section are one row, so that they are evenly spaced, and so are its cameras: a row
    /// has elements of one kind. Whichever kind comes first in the section is shown first.
    ///
    /// - Parameter maximumRowSize: how many elements CarPlay shows of a row. The rest go in another.
    static func rows(of items: [CarPlayDashboardItem], maximumRowSize: Int) -> [[CarPlayDashboardItem]] {
        let cameras = items.filter { $0.camera != nil }
        let tiles = items.filter { $0.camera == nil }
        let groups = items.first?.camera == nil ? [tiles, cameras] : [cameras, tiles]
        return groups.flatMap { group in
            stride(from: 0, to: group.count, by: maximumRowSize).map { start in
                Array(group[start ..< min(start + maximumRowSize, group.count)])
            }
        }
    }
}
#endif
