#if os(watchOS)
import HADashboardKit

extension HADashboardSection {
    /// The cards of the section, and of those inside it, that have a place on a watch.
    var watchCards: [HADashboardCard] {
        guard !isDisabled else {
            return []
        }
        return (cards + sections.flatMap(\.watchCards)).filter { !$0.isDisabled && $0.isOnWatch }
    }

    /// Whether there is anything to show of the section: a heading over cards that are all left out is not.
    var hasCardsOnWatch: Bool {
        watchCards.contains { !$0.isHeading }
    }
}
#endif
