#if os(tvOS)
@testable import HADashboardTVKit
import Testing

struct CardSizeTests {
    private func card(_ value: HADashboardValue) -> HADashboardCard {
        HADashboardParser.card(from: value)
    }

    @Test func aTileIsAQuarterOfTheScreen() {
        #expect(card(["type": "tile", "entity": "light.a"]).tvColumns == 6)
    }

    @Test func aHeadingIsTheWholeOfIt() {
        #expect(card(["type": "heading", "heading": "Kitchen"]).tvColumns == 24)
    }

    @Test func aCardKeepsTheSizeItAsksFor() {
        let wide = card(["type": "tile", "entity": "light.a", "grid_options": ["columns": 12, "rows": 2]])
        #expect(wide.tvColumns == 12)
    }

    @Test func onlyACardThatGrowsIsGivenMoreRows() {
        let options: HADashboardValue = ["rows": 3]
        #expect(card(["type": "tile", "entity": "light.a", "grid_options": options]).tvRows == nil)
        #expect(card(["type": "map", "entities": ["person.a"], "grid_options": options]).tvRows == 3)
    }

    @Test func aCardIsNeverTooSmallToRead() {
        let narrow = card(["type": "tile", "entity": "light.a", "grid_options": ["columns": 3]])
        #expect(narrow.tvColumns == 6)
    }

    @Test func fullIsTheWholeRow() {
        let full = card(["type": "tile", "entity": "light.a", "grid_options": ["columns": "full"]])
        #expect(full.tvColumns == 24)
    }

    @Test func aConditionalCardIsTheSizeOfTheOneInIt() {
        let conditional = card([
            "type": "conditional",
            "conditions": [["condition": "state", "entity": "light.a", "state": "on"]],
            "card": ["type": "tile", "entity": "light.a"],
        ])
        #expect(conditional.tvColumns == 6)
    }
}
#endif
