#if os(tvOS)
@testable import HADashboardTVKit
import Testing

struct TVDashboardGridTests {
    private func columns(_ spans: [Int]) -> [[Int]] {
        TVDashboardGrid.flow(spans: spans, columns: 24).map { $0.map(\.column) }
    }

    @Test func fourTilesShareARow() {
        #expect(columns([6, 6, 6, 6, 6]) == [[0, 6, 12, 18], [0]])
    }

    @Test func aHeadingHasARowToItself() {
        #expect(columns([24, 6, 6]) == [[0], [0, 6]])
    }

    @Test func aCardThatDoesNotFitStartsTheNextRow() {
        #expect(columns([12, 6, 12]) == [[0, 12], [0]])
    }

    @Test func nothingHasNoRows() {
        #expect(columns([]).isEmpty)
    }
}
#endif
