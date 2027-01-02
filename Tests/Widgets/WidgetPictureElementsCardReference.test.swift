import Foundation
@testable import HomeAssistant
import Shared
import Testing

/// A card has no identifier, so a widget knows its card by the picture and the title it shows.
struct WidgetPictureElementsCardReferenceTests {
    private static func cards(_ cards: [[String: Any]]) -> [HADashboardPictureElementsCard] {
        cards.map { HADashboardPictureElementsCard(value: .init(any: $0)) }
    }

    private static func references(_ cards: [[String: Any]]) -> [WidgetPictureElementsCardReference] {
        WidgetPictureElementsCardReference.references(
            serverId: "server",
            dashboardPath: "floor-plan",
            cards: Self.cards(cards)
        )
    }

    @Test func aReferenceSurvivesItsIdentifier() {
        let reference = WidgetPictureElementsCardReference(
            serverId: "server",
            dashboardPath: "floor-plan",
            picture: "/local/plans/ground floor.png",
            title: "Lights | 一樓 50%",
            ordinal: 2
        )
        #expect(WidgetPictureElementsCardReference(id: reference.id) == reference)
        #expect(reference.id.split(separator: "|").count == 5)

        var untitled = reference
        untitled.title = nil
        #expect(WidgetPictureElementsCardReference(id: untitled.id) == untitled)
        #expect(untitled.fileName != reference.fileName)
        #expect(reference.fileName.count == 64)

        #expect(WidgetPictureElementsCardReference(id: "server|floor-plan|2") == nil)
        #expect(WidgetPictureElementsCardReference(id: "server|floor-plan|first|/local/plan.png|") == nil)
    }

    @Test func aCardIsFoundWhereverItIsMovedTo() throws {
        let ground: [String: Any] = ["title": "Ground floor", "image": "/local/ground.png"]
        let first: [String: Any] = ["image": "/local/first.png", "elements": [["type": "state-icon"]]]
        let garden: [String: Any] = ["image": "/local/garden.png"]
        let picked = try #require(Self.references([ground, first]).last)
        #expect(picked.picture == "/local/first.png")
        #expect(picked.ordinal == 0)

        // Another card in front of it, the cards in another order, and its icons edited.
        #expect(picked.card(in: Self.cards([garden, ground, first]))?.image?.source == "/local/first.png")
        #expect(picked.card(in: Self.cards([first, garden, ground]))?.image?.source == "/local/first.png")
        #expect(picked.card(in: Self.cards([["image": "/local/first.png"], ground]))?.elements.isEmpty == true)
    }

    @Test func theVersionOfThePictureIsNotPartOfIt() throws {
        let picked = try #require(Self.references([["image": "/local/plan.png?v=1"]]).first)
        #expect(picked.picture == "/local/plan.png")
        #expect(picked.card(in: Self.cards([["image": "/local/plan.png?v=2"]])) != nil)
    }

    @Test func theCardThatTookItsPlaceIsNotIt() throws {
        let ground: [String: Any] = ["title": "Ground floor", "image": "/local/ground.png"]
        let first: [String: Any] = ["title": "First floor", "image": "/local/first.png"]
        let picked = try #require(Self.references([ground, first]).last)

        #expect(picked.card(in: Self.cards([ground])) == nil)
        #expect(picked.card(in: Self.cards([ground, ["image": "/local/garden.png"]])) == nil)
        #expect(picked.card(in: Self.cards([])) == nil)
        // The same picture under another title is another card too, and so is a camera.
        #expect(picked.card(in: Self.cards([ground, ["title": "Heating", "image": "/local/first.png"]])) == nil)
        #expect(picked.card(in: Self.cards([ground, ["title": "First floor", "camera_image": "camera.a"]])) == nil)
    }

    @Test func cardsThatShowTheSameAreToldApartByTheirOrder() throws {
        let lights: [String: Any] = ["image": "/local/plan.png", "elements": [["type": "state-icon"]]]
        let heating: [String: Any] = ["image": "/local/plan.png"]
        let references = Self.references([lights, heating, ["title": "Lights", "image": "/local/plan.png"]])
        #expect(references.map(\.ordinal) == [0, 1, 0])
        #expect(Set(references.map(\.id)).count == 3)

        // A card with another picture does not come between them.
        let other: [String: Any] = ["image": "/local/garden.png"]
        #expect(references[1].card(in: Self.cards([other, lights, other, heating]))?.elements.isEmpty == true)
        #expect(references[0].card(in: Self.cards([other, lights, other, heating]))?.elements.count == 1)
        // With one of them removed, the second is no longer there to be found.
        #expect(references[1].card(in: Self.cards([heating])) == nil)
    }
}
