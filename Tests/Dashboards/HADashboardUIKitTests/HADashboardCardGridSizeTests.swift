@testable import HADashboardUIKit
import Testing

/// How much of a section's grid a card takes: its type's sizing, under what its configuration asks
/// for, within the type's limits.
@MainActor
struct HADashboardCardGridSizeTests {
    private func size(_ yaml: String) -> HADashboardCardGridSize {
        DashboardPreviewFixtures.card(yaml: yaml).gridSize
    }

    @Test func optionsAreKeptWithinTheirLimits() {
        let options = HADashboardGridOptions(columns: .count(2), rows: .count(9), minColumns: 3, maxRows: 4)

        #expect(HADashboardCardGridSize(options: options) == HADashboardCardGridSize(
            columns: .count(3),
            rows: .count(4)
        ))
        #expect(HADashboardCardGridSize(options: HADashboardGridOptions()) == HADashboardCardGridSize(
            columns: .count(12),
            rows: .auto
        ))
    }

    @Test func aTileIsHalfAWidthAndARowForItselfAndEachFeature() {
        #expect(size("type: tile\nentity: light.ceiling") == HADashboardCardGridSize(
            columns: .count(6),
            rows: .count(1)
        ))
        #expect(size("""
        type: tile
        entity: light.ceiling
        features:
          - type: light-brightness
          - type: toggle
        """) == HADashboardCardGridSize(columns: .count(6), rows: .count(3)))
        #expect(size("type: tile\nentity: light.ceiling\nvertical: true") == HADashboardCardGridSize(
            columns: .count(6),
            rows: .count(2)
        ))
    }

    @Test func inlineFeaturesSitBesideTheNameAndTheRestGoTwoToARow() {
        #expect(size("""
        type: tile
        entity: light.ceiling
        features_position: inline
        features:
          - type: light-brightness
          - type: toggle
          - type: toggle
        """) == HADashboardCardGridSize(columns: .count(12), rows: .count(2)))
    }

    @Test func whatTheConfigurationAsksForWinsWithinTheTypesLimits() {
        #expect(size("""
        type: tile
        entity: light.ceiling
        grid_options:
          columns: 12
        """) == HADashboardCardGridSize(columns: .count(12), rows: .count(1)))
        // A tile is never narrower than six columns.
        #expect(size("""
        type: tile
        entity: light.ceiling
        grid_options:
          columns: 3
        """) == HADashboardCardGridSize(columns: .count(6), rows: .count(1)))
    }

    @Test func eachTypeAsksForItsOwnSize() {
        #expect(size("type: heading\nheading: Living room") == HADashboardCardGridSize(columns: .full, rows: .auto))
        #expect(size("type: entity\nentity: sensor.living_room_temperature") == HADashboardCardGridSize(
            columns: .count(6),
            rows: .count(2)
        ))
        #expect(size("type: thermostat\nentity: climate.living_room") == HADashboardCardGridSize(
            columns: .count(12),
            rows: .auto
        ))
        #expect(size("type: markdown\ncontent: Hi") == HADashboardCardGridSize(columns: .count(12), rows: .auto))
        #expect(size("type: button\nentity: light.ceiling") == HADashboardCardGridSize(columns: .count(6), rows: .auto))
        #expect(
            size("type: button\nentity: light.ceiling\nshow_name: false\nshow_state: false")
                == HADashboardCardGridSize(columns: .count(3), rows: .auto)
        )
    }

    @Test func aSensorWithAGraphIsAsTallAsItNeeds() {
        #expect(size("type: sensor\nentity: sensor.living_room_temperature\ngraph: line") == HADashboardCardGridSize(
            columns: .count(6),
            rows: .auto
        ))
        #expect(size("type: sensor\nentity: sensor.living_room_temperature") == HADashboardCardGridSize(
            columns: .count(6),
            rows: .count(2)
        ))
    }

    @Test func aConditionalCardTakesTheSizeOfTheCardItShows() {
        #expect(size("""
        type: conditional
        conditions:
          - condition: state
            entity: light.ceiling
            state: "on"
        card:
          type: tile
          entity: light.ceiling
        """) == HADashboardCardGridSize(columns: .count(6), rows: .count(1)))
    }

    @Test func aHistoryGraphIsTheFullWidthAndAtLeastHalfOfIt() {
        #expect(size("type: history-graph\nentities:\n  - sensor.power") == HADashboardCardGridSize(
            columns: .count(12),
            rows: .auto
        ))
        #expect(size("""
        type: history-graph
        entities:
          - sensor.power
        grid_options:
          columns: 3
          rows: 1
        """) == HADashboardCardGridSize(columns: .count(6), rows: .count(2)))
    }

    @Test func aStatisticsGraphIsTheFullWidthAndAtLeastThreeRows() {
        #expect(size("""
        type: statistics-graph
        entities:
          - sensor.power
        grid_options:
          rows: 1
        """) == HADashboardCardGridSize(columns: .count(12), rows: .count(3)))
    }

    @Test func aStatisticIsHalfAWidthAndTwoRows() {
        #expect(size("type: statistic\nentity: sensor.energy\nstat_type: change") == HADashboardCardGridSize(
            columns: .count(6),
            rows: .count(2)
        ))
    }

    @Test func aDistributionIsTheFullWidthAndAsTallAsItsLegend() {
        #expect(size("type: distribution\nentities:\n  - sensor.power") == HADashboardCardGridSize(
            columns: .count(12),
            rows: .auto
        ))
    }

    @Test func aMapIsTheFullWidthAndFourRows() {
        #expect(size("type: map\nshow_all: true") == HADashboardCardGridSize(columns: .full, rows: .count(4)))
    }
}
