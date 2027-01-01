@testable import HADashboardUIKit
import Testing

/// Which of a section's cards are drawn.
@MainActor
struct DashboardSectionCardsTests {
    @Test func aDisabledCardIsNotDrawnAndTheOthersKeepTheirPlace() throws {
        let section = try #require(HADashboardParser.view(from: ["type": "sections", "sections": [["cards": [
            ["type": "tile", "entity": "light.a"],
            ["type": "tile", "entity": "light.b", "disabled": true],
            ["type": "tile", "entity": "light.c"],
        ]]]]).sections.first)
        let cards = DashboardSectionView.cards(of: section)
        #expect(cards.compactMap(\.card.entityId) == ["light.a", "light.c"])
        #expect(cards.map(\.card.configIndex) == [0, 2])
    }
}
