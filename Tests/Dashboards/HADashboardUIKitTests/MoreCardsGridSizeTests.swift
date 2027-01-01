@testable import HADashboardUIKit
import Testing

/// The sizes of the cards drawn natively after the first ones: each type's `getGridOptions`, or the
/// width of a section column and the height of the content where the frontend has none.
@MainActor
struct MoreCardsGridSizeTests {
    private func size(_ yaml: String) -> HADashboardCardGridSize {
        DashboardPreviewFixtures.card(yaml: yaml).gridSize
    }

    @Test func aHumidifierTakesTheWholeWidthAndTheHeightOfItsDial() {
        #expect(size("type: humidifier\nentity: humidifier.bedroom") == HADashboardCardGridSize(
            columns: .count(12),
            rows: .auto
        ))
        #expect(size("""
        type: humidifier
        entity: humidifier.bedroom
        grid_options:
          columns: 3
        """) == HADashboardCardGridSize(columns: .count(6), rows: .auto))
    }

    @Test func aCalendarTakesAWholeSectionColumnAtLeastAThirdWide() {
        #expect(size("type: calendar\nentities: [calendar.family]") == HADashboardCardGridSize(
            columns: .count(12),
            rows: .auto
        ))
        #expect(
            size("type: calendar\nentities: [calendar.family]\ngrid_options:\n  columns: 2") ==
                HADashboardCardGridSize(
                    columns: .count(4),
                    rows: .auto
                )
        )
    }

    @Test func aDateIsAsLargeAsItsSize() {
        #expect(size("type: date") == HADashboardCardGridSize(columns: .count(6), rows: .count(1)))
        #expect(size("type: date\ndate_size: medium") == HADashboardCardGridSize(columns: .count(6), rows: .count(2)))
        #expect(size("type: date\ndate_size: large") == HADashboardCardGridSize(columns: .count(12), rows: .count(3)))
        #expect(size("type: date\ndate_size: large\ngrid_options:\n  rows: 9") == HADashboardCardGridSize(
            columns: .count(12),
            rows: .count(4)
        ))
    }

    @Test func anErrorIsHalfAWidthAndARow() {
        #expect(size("type: error\nerror: Broken") == HADashboardCardGridSize(columns: .count(6), rows: .count(1)))
    }

    @Test func anEntityFilterIsAsLargeAsTheCardItShows() {
        #expect(
            size("type: entity-filter\nentities: [light.ceiling]\nstate_filter: [\"on\"]") ==
                HADashboardCardGridSize(
                    columns: .count(12),
                    rows: .auto
                )
        )
        #expect(size("""
        type: entity-filter
        entities: [light.ceiling]
        state_filter: ["on"]
        card:
          type: glance
        """) == HADashboardCardGridSize(columns: .count(12), rows: .auto))
    }
}
