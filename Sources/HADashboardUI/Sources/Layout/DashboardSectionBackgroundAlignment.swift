/// Which sections without a background sit beside one that has one, and so are moved down and
/// up by the space the background takes, to stay in line with their neighbour: the frontend's
/// `computeSectionsBackgroundAlignment`.
enum DashboardSectionBackgroundAlignment {
    /// - Parameters:
    ///   - sections: the visible sections in order, each with the columns it asks for and
    ///     whether it has a background.
    ///   - columnCount: how many columns the sections are laid out in.
    /// - Returns: the places in `sections` of the ones to move.
    static func sectionsNeedingMargin(
        _ sections: [(columnSpan: Int, hasBackground: Bool)],
        columnCount: Int
    ) -> Set<Int> {
        // In one column no section has a neighbour.
        guard columnCount > 1 else { return [] }
        // Rows fill as a grid fills them: a section that does not fit starts the next.
        var rows: [[Int]] = [[]]
        var columnsUsed = 0
        for (index, section) in sections.enumerated() {
            let span = min(max(section.columnSpan, 1), columnCount)
            if columnsUsed + span > columnCount {
                rows.append([])
                columnsUsed = 0
            }
            columnsUsed += span
            rows[rows.count - 1].append(index)
        }
        return Set(rows.flatMap { row in
            row.contains { sections[$0].hasBackground } ? row.filter { !sections[$0].hasBackground } : []
        })
    }
}
