import Foundation
@testable import HomeAssistant
import Shared
import Testing

struct WidgetPictureElementsCardFinderTests {
    @Test func findsCardsHoweverDeepTheyAreNested() {
        let dashboard: [String: Any] = ["views": [
            ["cards": [["type": "custom:wrapper", "card": ["type": "picture-elements", "title": "Wrapped"]]]],
            ["type": "sections", "sections": [["cards": [
                ["type": "tile", "entity": "light.kitchen"],
                ["type": "vertical-stack", "cards": [["type": "picture-elements", "title": "Stacked"]]],
            ]]]],
        ]]
        let cards = WidgetPictureElementsCardFinder.cards(in: .init(any: dashboard))
        #expect(cards.map(\.title) == ["Wrapped", "Stacked"])
    }

    @Test func aDashboardWithoutCardsHasNone() {
        #expect(WidgetPictureElementsCardFinder.cards(in: .init(any: ["strategy": ["type": "home"]])).isEmpty)
    }
}
