#if !os(macOS)
import Foundation

public struct WatchSummariesOnScreen {
    public private(set) var cards: [HADashboardHomeSummaryCard] = []

    public init() {}

    public mutating func start(_ card: HADashboardHomeSummaryCard) {
        cards.append(card)
    }

    public mutating func stop(_ card: HADashboardHomeSummaryCard) {
        guard let index = cards.firstIndex(of: card) else { return }
        cards.remove(at: index)
    }
}
#endif
