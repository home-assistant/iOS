#if os(iOS)
@testable import HADashboardUIKit
import SwiftUI
import Testing

/// The room cards get in a grid or a stack, a dial in its card, and a colour that is dimmed.
struct DashboardCardLayoutTests {
    @Test func aStackHasAColumnPerCardAndAGridAsManyAsItSays() {
        #expect(DashboardCardGrid().columnCount(3) == 3)
        #expect(DashboardCardGrid().columnCount(0) == 1)
        #expect(DashboardCardGrid(columns: 2).columnCount(5) == 2)
        #expect(DashboardCardGrid(columns: 0).columnCount(5) == 1)
    }

    @Test func columnsShareTheWidthTheSpacesLeave() {
        #expect(DashboardCardGrid().columnWidth(in: 316, columns: 3) == 100)
        #expect(DashboardCardGrid().columnWidth(in: 4, columns: 3) == 0)
    }

    @Test func aRowIsAsTallAsItsTallestCard() {
        let heights = DashboardCardGrid(columns: 2).rowHeights(cards: [50, 80, 30], columns: 2, columnWidth: 100)
        #expect(heights == [80, 30])
    }

    @Test func theRowsOfASquareGridAreAlikeAndNoFlatterThanASquare() {
        let grid = DashboardCardGrid(columns: 2, isSquare: true)
        #expect(grid.rowHeights(cards: [50, 80, 30], columns: 2, columnWidth: 100) == [100, 100])
        #expect(grid.rowHeights(cards: [50, 180, 30], columns: 2, columnWidth: 100) == [180, 180])
    }

    @Test func aDialGrowsWithItsCardUpToTheFrontends() {
        #expect(DashboardDialSquare.diameter(in: CGSize(width: 200, height: 300)) == 184)
        #expect(DashboardDialSquare.diameter(in: CGSize(width: 900, height: 900)) == 320)
        #expect(DashboardDialSquare.diameter(in: .zero) == 0)
    }

    @Test func aDimmedColourKeepsItsHue() {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        let dimmed = UIColor(Color(red: 1, green: 0.5, blue: 0, opacity: 0.8).dimmed(by: 0.5))
        dimmed.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #expect(abs(red - 0.5) < 0.01)
        #expect(abs(green - 0.25) < 0.01)
        #expect(blue < 0.01)
        #expect(abs(alpha - 0.8) < 0.01)
        #expect(Color.red.dimmed(by: 1) == .red)
    }
}
#endif
