#if os(watchOS)
import Foundation
@testable import HADashboardWatchKit
import Testing

// swiftformat:disable hoistAwait hoistTry

struct WatchDashboardLayoutTests {
    @Test func tilesShareARowWhenTheyFit() {
        #expect(WatchDashboardGrid.rows(spans: [2, 1, 1, 1, 2]) == [[0], [1, 2], [3], [4]])
        #expect(WatchDashboardGrid.rows(spans: []).isEmpty)
    }

    @Test func aDashboardThatWaitsForTheServerIsDrawnWithoutColour() {
        #expect(WatchDashboardWaitingModifier.saturation(whileWaiting: true) == 0)
        #expect(WatchDashboardWaitingModifier.saturation(whileWaiting: false) == 1)
    }

    @Test func readingsStartANewLineWhenTheNextDoesNotFit() {
        #expect(WatchDashboardFlow.lines(widths: [60, 40, 70, 50, 45], in: 180, spacing: 10) == [[0, 1], [2, 3], [4]])
        #expect(WatchDashboardFlow.lines(widths: [60, 40], in: 180, spacing: 10) == [[0, 1]])
        #expect(WatchDashboardFlow.lines(widths: [85, 85], in: 180, spacing: 10) == [[0, 1]])
        #expect(WatchDashboardFlow.lines(widths: [85, 86], in: 180, spacing: 10) == [[0], [1]])
        #expect(WatchDashboardFlow.lines(widths: [200, 40], in: 180, spacing: 10) == [[0], [1]])
        #expect(WatchDashboardFlow.lines(widths: [], in: 180, spacing: 10).isEmpty)
    }

    @Test(arguments: [
        ("type: area\narea: kitchen", 1),
        ("type: home-summary\nsummary: light", 1),
        ("type: tile\nentity: light.a", 2),
        ("type: button\nname: Leave", 1),
        ("type: button\nentity: light.a", 2),
        ("type: conditional\nconditions: []\ncard: {type: area, area: kitchen}", 1),
    ])
    func whatLeadsToAPageIsHalfAsWideAsAnEntity(yaml: String, columns: Int) throws {
        #expect(try HADashboardParser.card(yaml: yaml).watchColumns == columns)
    }

    @Test(arguments: [
        "type: map",
        "type: iframe\nurl: /a",
        "type: custom:card",
        "type: repairs",
        "type: history-graph",
    ])
    func whatHasNoPlaceOnAWatchIsLeftOut(yaml: String) throws {
        #expect(try !HADashboardParser.card(yaml: yaml).isOnWatch)
    }

    @Test func aHeadingOverNothingIsLeftOutWithIt() throws {
        let view = try #require(try HADashboardParser.dashboard(yaml: """
        views:
          - sections:
              - cards: [{type: heading, heading: Map}, {type: map}]
              - cards: [{type: heading, heading: Lights}, {type: tile, entity: light.a}]
              - disabled: true
                cards: [{type: tile, entity: light.a}]
        """).views.first)
        #expect(view.sections.map(\.hasCardsOnWatch) == [false, true, false])
        #expect(view.hasContentOnWatch)
        #expect(
            try HADashboardParser.dashboard(yaml: "views: [{cards: [{type: map}]}]").views.first?
                .hasContentOnWatch == false
        )
    }

    @Test func aSectionIsThereWhileOneOfItsCardsShows() throws {
        let cards = try [
            "type: heading\nheading: Lights",
            "type: tile\nentity: light.a\nvisibility: [{condition: state, entity: light.a, state: 'on'}]",
        ].map(HADashboardParser.card(yaml:))
        #expect(WatchDashboardSectionView.cardConditions(cards)?.count == 1)
        #expect(
            try WatchDashboardSectionView
                .cardConditions([HADashboardParser.card(yaml: "type: tile\nentity: a.b")]) == nil
        )
    }
}
#endif
