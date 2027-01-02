#if os(tvOS)
extension HADashboardView {
    /// The sections to draw one under the other, in order.
    ///
    /// The frontend has a sidebar beside the sections of a wide screen. Where a narrow one has none, a
    /// view can have the same content among its sections, for one column only: the home's summaries, under
    /// the favorites. The television is wide but has one column too, so it takes those in place of the
    /// sidebar, and puts a sidebar that has nothing of the kind at the end.
    ///
    /// - Parameters:
    ///   - wide: What conditions are checked against on the television.
    ///   - oneColumn: The same on a screen with room for one column.
    ///   - showsCustomCards: Whether custom cards get their placeholder.
    func sectionsOnTV(
        wide: HADashboardConditionContext,
        oneColumn: HADashboardConditionContext,
        showsCustomCards: Bool
    ) -> [HADashboardSection] {
        let shown = { (section: HADashboardSection) in
            !section.isDisabled && section.hasCardsOnTV(showsCustomCards: showsCustomCards)
        }
        let isWide = { (section: HADashboardSection) in section.visibility.areMet(in: wide) }
        let isOneColumn = { (section: HADashboardSection) in section.visibility.areMet(in: oneColumn) }
        let sections = sections.filter(shown)
        guard let sidebar, sidebar.visibility.areMet(in: wide) else {
            return sections.filter(isWide)
        }
        if sections.contains(where: { !isWide($0) && isOneColumn($0) }) {
            return sections.filter { isWide($0) || isOneColumn($0) }
        }
        return sections.filter(isWide) + sidebar.sections.filter { shown($0) && isWide($0) }
    }
}
#endif
