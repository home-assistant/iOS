import Foundation

public extension HomeSummaryCalculator {
    func entityIds(
        readBy cards: [HADashboardHomeSummaryCard],
        state: (_ entityId: String) -> String?
    ) -> Set<String> {
        var entityIds = Set<String>()
        for card in cards {
            _ = status(of: card) { entityId in
                entityIds.insert(entityId)
                return state(entityId)
            }
        }
        entityIds.remove("")
        return entityIds
    }
}
