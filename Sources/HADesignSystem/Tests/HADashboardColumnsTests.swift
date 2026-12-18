import CoreGraphics
@testable import HADesignSystem
import Testing

/// The column arithmetic of a sections view, against what `hui-sections-view` lays out for the same
/// widths. A view with the wrong number of columns still looks like a dashboard, so only numbers
/// catch it.
struct HADashboardColumnsTests {
    /// A phone: one column, and the narrow 8 pt gap the frontend uses below 600 pt.
    @Test func aPhoneHasOneColumnAndTheNarrowGap() {
        let columns = HADashboardColumns(width: 393, maxColumns: 4)
        #expect(columns == HADashboardColumns(width: 393, maxColumns: 1))
        #expect(columns.available == 1)
        #expect(columns.spacing == 8)
    }

    /// 600 pt is still narrow; one point more is not.
    @Test func theGapWidensPastSixHundredPoints() {
        #expect(HADashboardColumns(width: 600, maxColumns: 4).spacing == 8)
        #expect(HADashboardColumns(width: 601, maxColumns: 4).spacing == 32)
    }

    /// n columns need n × 320 plus a gap between each and a margin either side: (n + 1) gaps.
    @Test(arguments: [
        (CGFloat(735), 1),
        (CGFloat(736), 2),
        (CGFloat(1087), 2),
        (CGFloat(1088), 3),
        (CGFloat(1440), 4),
    ])
    func columnsAppearExactlyWhenTheyFit(width: CGFloat, expected: Int) {
        #expect(HADashboardColumns(width: width, maxColumns: 10).available == expected)
    }

    @Test func theViewsMaximumCapsWhatFits() {
        #expect(HADashboardColumns(width: 2000, maxColumns: 2).available == 2)
    }

    /// A width too small for even one column, or a nonsensical `max_columns`, still lays out one.
    @Test func thereIsAlwaysAtLeastOneColumn() {
        #expect(HADashboardColumns(width: 100, maxColumns: 4).available == 1)
        #expect(HADashboardColumns(width: 1408, maxColumns: 0).available == 1)
        #expect(HADashboardColumns(width: 1408, maxColumns: -3).available == 1)
    }

    /// A view with one short section does not spread it over four columns; a sidebar takes one more.
    @Test func theCountIsWhatTheContentFillsUpToWhatIsAvailable() {
        let columns = HADashboardColumns(width: 1440, maxColumns: 4)
        #expect(columns.count(sectionColumns: 1, hasSidebar: false) == 1)
        #expect(columns.count(sectionColumns: 1, hasSidebar: true) == 2)
        #expect(columns.count(sectionColumns: 4, hasSidebar: true) == 4)
        #expect(columns.count(sectionColumns: 0, hasSidebar: false) == 1)
    }

    @Test func contentStopsGrowingAtFiveHundredPointsAColumn() {
        let columns = HADashboardColumns(width: 1408, maxColumns: 4)
        #expect(columns.maximumContentWidth(count: 1) == 500)
        #expect(columns.maximumContentWidth(count: 3) == CGFloat(3 * 500 + 2 * 32))
    }
}
