#if !os(macOS)
import Foundation

public extension HomeSummaryCalculator {
    private static let stateOfAnEmptyBattery = "0"

    func entityIds(
        readBy cards: [HADashboardHomeSummaryCard],
        state: (_ entityId: String) -> String?
    ) -> Set<String> {
        var entityIds = Set<String>()
        func read(_ card: HADashboardHomeSummaryCard, state: (_ entityId: String) -> String?) {
            _ = status(of: card) { entityId in
                entityIds.insert(entityId)
                return state(entityId)
            }
        }
        for card in cards {
            read(card, state: state)
            read(card) { _ in Self.stateOfAnEmptyBattery }
        }
        entityIds.remove("")
        return entityIds
    }
}
#endif
