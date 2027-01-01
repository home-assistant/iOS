import HADashboardRuntimeKit
@testable import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// A masonry view flows its cards into columns by their sizes, so moving one can move the others too.
@MainActor
struct DashboardMasonryViewReorderTests {
    private static func view(_ names: [String]) -> HADashboardValue {
        ["cards": .array(names.map { ["type": "entity", "entity": .string("light.\($0)")] })]
    }

    private func columns(_ arrangement: DashboardCardArrangement) -> [String] {
        DashboardMasonryView.columns(of: arrangement, count: 2, needsKeypad: { _ in true }).map { column in
            column.compactMap { $0.card.entityId?.split(separator: ".").last }.joined()
        }
    }

    /// What is drawn while a card is dragged is what is drawn once it is dropped and saved there.
    @Test(arguments: 0 ..< 5, 0 ..< 5)
    func theCardsAreDrawnWhereTheyWillBeOnceSaved(dragged: Int, onto: Int) throws {
        let stored = Self.view(["a", "b", "c", "d", "e"])
        let arrangement = DashboardMasonryView.arrangement(of: HADashboardParser.view(from: stored).cards)
        let cards = try #require(arrangement.cards[DashboardMasonryView.collection])
        guard dragged != onto else {
            return
        }
        let preview = try #require(arrangement.moving(cards[dragged].id, toPlaceOf: cards[onto].id))
        let place = try #require(preview.position(of: cards[dragged].id))
        let move = try #require(arrangement.move(
            cards[dragged].id,
            to: place.position,
            in: place.collection,
            view: .view(0)
        ))

        let saved = try DashboardDocument(raw: ["views": [stored]]).moving(move.source, to: move.destination)

        let view = try HADashboardParser.view(from: #require(try saved.value(at: .view(0))))
        #expect(columns(preview) == columns(DashboardMasonryView.arrangement(of: view.cards)))
    }

    /// Four cards of the same size: the first three fill a column before the other gets one.
    @Test func aCardMovedToAnotherColumnCanComeBackInItsOwn() throws {
        let arrangement = DashboardMasonryView.arrangement(
            of: HADashboardParser.view(from: Self.view(["a", "b", "c", "d"])).cards
        )
        let cards = try #require(arrangement.cards[DashboardMasonryView.collection])
        let before = columns(arrangement)
        let moved = try #require(arrangement.moving(
            cards[0].id,
            to: .before(cards[3].id),
            in: DashboardMasonryView.collection
        ))
        #expect(columns(moved).map(\.count) == before.map(\.count))
        #expect(columns(moved).joined() == "bcad")
    }
}
