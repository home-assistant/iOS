@testable import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// Where a card ends up when it is dropped between others, on the screen and in the configuration.
struct DashboardCardArrangementTests {
    private typealias Position = DashboardCardArrangement.Position

    private let first = DashboardCardCollection(list: ["sections", 0, "cards"])
    private let second = DashboardCardCollection(list: ["sections", 1, "cards"])
    private let view = DashboardConfigPath.view(3)

    /// Two sections: a, b, c, d and x, y. The configuration has a disabled card before y.
    private var arrangement: DashboardCardArrangement {
        let view = HADashboardParser.view(from: [
            "type": "sections",
            "sections": [
                ["cards": .array(["a", "b", "c", "d"].map(Self.tile))],
                ["cards": .array([Self.tile("x"), ["type": "tile", "entity": "light.gone", "disabled": true],
                                  Self.tile("y")])],
            ],
        ])
        return DashboardSectionsView.arrangement(of: view.sections)
    }

    private static func tile(_ name: String) -> HADashboardValue {
        ["type": "tile", "entity": .string("light.\(name)")]
    }

    private func names(_ arrangement: DashboardCardArrangement?, _ collection: DashboardCardCollection) -> String {
        (arrangement?.cards[collection] ?? []).compactMap { $0.card.entityId?.split(separator: ".").last }.joined()
    }

    private func id(_ name: String) throws -> DashboardReorderableCard.ID {
        try #require(arrangement.cards.values.joined().first { $0.card.entityId == "light.\(name)" }).id
    }

    @Test func aCardGoesBeforeAnotherOrToTheEnd() throws {
        let forward = try arrangement.moving(id("a"), to: .before(id("d")), in: first)
        #expect(names(forward, first) == "bcad")
        let backward = try arrangement.moving(id("d"), to: .before(id("a")), in: first)
        #expect(names(backward, first) == "dabc")
        let last = try arrangement.moving(id("b"), to: .end, in: first)
        #expect(names(last, first) == "acdb")
        let across = try arrangement.moving(id("b"), to: .before(id("y")), in: second)
        #expect(names(across, first) == "acd")
        #expect(names(across, second).hasSuffix("by"))
    }

    /// The one that makes room goes to the side the card comes from.
    @Test func aCardTakesThePlaceOfAnother() throws {
        #expect(try names(arrangement.moving(id("a"), toPlaceOf: id("c")), first) == "bcad")
        #expect(try names(arrangement.moving(id("a"), toPlaceOf: id("d")), first) == "bcda")
        #expect(try names(arrangement.moving(id("d"), toPlaceOf: id("b")), first) == "adbc")
        let across = try arrangement.moving(id("a"), toPlaceOf: id("x"))
        #expect(names(across, first) == "bcd")
        #expect(names(across, second).hasPrefix("ax"))
        #expect(try arrangement.moving(id("a"), toPlaceOf: "unknown") == nil)
    }

    @Test func aPlaceIsSaidByTheCardAfterIt() throws {
        let b = try #require(try arrangement.position(of: id("b")))
        #expect(b.collection == first)
        #expect(try b.position == .before(id("c")))
        #expect(try arrangement.position(of: id("d"))?.position == .end)
        #expect(arrangement.position(of: "unknown") == nil)
    }

    @Test func aCardThatStaysWhereItIsMovesNothing() throws {
        #expect(try arrangement.moving(id("a"), to: .before(id("b")), in: first) == nil)
        #expect(try arrangement.moving(id("a"), to: .before(id("a")), in: first) == nil)
        #expect(try arrangement.moving(id("d"), to: .end, in: first) == nil)
        #expect(arrangement.moving("unknown", to: .end, in: first) == nil)
        #expect(try arrangement.moving(id("a"), to: .end, in: DashboardCardCollection(list: ["cards"])) == nil)
        #expect(try arrangement.move(id("d"), to: .end, in: first, view: view) == nil)
    }

    private func path(_ section: Int, _ card: Int) -> DashboardConfigPath {
        view.appending(["sections", .index(section), "cards", .index(card)])
    }

    /// Within a list the place is where the card ends up, once it is taken from where it was.
    @Test func theConfigurationIsGivenThePlaceItEndsUpIn() throws {
        #expect(
            try arrangement.move(id("a"), to: .before(id("d")), in: first, view: view)
                == DashboardCardMove(from: path(0, 0), to: path(0, 2), beside: path(0, 3))
        )
        #expect(
            try arrangement.move(id("d"), to: .before(id("a")), in: first, view: view)
                == DashboardCardMove(from: path(0, 3), to: path(0, 0), beside: path(0, 0))
        )
        #expect(
            try arrangement.move(id("b"), to: .end, in: first, view: view)
                == DashboardCardMove(from: path(0, 1), to: path(0, 3), beside: path(0, 3))
        )
    }

    @Test func inAnotherSectionItGoesBeforeOrAfterItsNeighbor() throws {
        #expect(
            try arrangement.move(id("b"), to: .before(id("y")), in: second, view: view)
                == DashboardCardMove(from: path(0, 1), to: path(1, 2), beside: path(1, 2))
        )
        #expect(
            try arrangement.move(id("b"), to: .end, in: second, view: view)
                == DashboardCardMove(from: path(0, 1), to: path(1, 3), beside: path(1, 2))
        )
        let empty = DashboardCardCollection(list: ["sections", 2, "cards"])
        var cards = arrangement.cards
        cards[empty] = []
        #expect(
            try DashboardCardArrangement(cards).move(id("a"), to: .end, in: empty, view: view)
                == DashboardCardMove(from: path(0, 0), to: path(2, 0))
        )
    }

    /// A view that flows one list into columns: the place is counted in the list, not in the column.
    @Test func aColumnIsAPartOfItsList() throws {
        let cards = HADashboardParser.view(from: ["cards": .array(["a", "b", "c", "d"].map(Self.tile))]).cards
            .map { DashboardReorderableCard($0, scope: "card") }
        let left = DashboardCardCollection(list: ["cards"])
        let right = DashboardCardCollection(list: ["cards"], column: 1)
        let columns = DashboardCardArrangement([left: [cards[0], cards[2]], right: [cards[1], cards[3]]])
        let list = view.appending("cards")
        // After the last of the left column: c is third in the list, and a leaves from before it.
        #expect(
            columns.move(cards[1].id, to: .end, in: left, view: view)
                == DashboardCardMove(from: list.appending(1), to: list.appending(2), beside: list.appending(2))
        )
        #expect(
            columns.move(cards[0].id, to: .before(cards[3].id), in: right, view: view)
                == DashboardCardMove(from: list.appending(0), to: list.appending(2), beside: list.appending(3))
        )
    }

    @Test func aCardWithAHoldOfItsOwnIsNotDragged() {
        let view = HADashboardParser.view(from: ["cards": [
            ["type": "tile", "entity": "light.a", "hold_action": ["action": "toggle"]],
            ["type": "tile", "entity": "light.b"],
        ]])
        #expect(view.cards.map { DashboardReorderableCard($0, scope: "card").canBeDragged } == [false, true])
    }
}
