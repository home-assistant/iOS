#if os(tvOS)
extension HADashboardSection {
    /// Whether there is anything to show of the section on a television: a heading over cards that are
    /// all left out is not.
    func hasCardsOnTV(showsCustomCards: Bool) -> Bool {
        let shown = cards.filter { !$0.isDisabled }
        let hadContent = shown.contains { !$0.isHeading }
        return !shown.isEmpty
            && (!hadContent || shown.contains { !$0.isHeading && $0.isOnTV(showsCustomCards: showsCustomCards) })
    }
}
#endif
