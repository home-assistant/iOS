#if os(iOS)
@testable import HADashboardUIKit
import Testing

/// Where a masonry view puts its cards, as the frontend's `hui-masonry-view` does.
struct HADashboardMasonryTests {
    @Test(arguments: [
        (299.0, 1), (402.0, 1), (599.0, 1), (600.0, 2), (834.0, 2), (900.0, 3), (1199.0, 3), (1200.0, 4), (1600.0, 4),
    ])
    func aWiderViewHasMoreColumns(width: Double, columns: Int) {
        #expect(HADashboardMasonry.columnCount(width: width, cardCount: 10) == columns)
    }

    @Test func thereAreNoMoreColumnsThanCards() {
        #expect(HADashboardMasonry.columnCount(width: 1600, cardCount: 2) == 2)
        #expect(HADashboardMasonry.columnCount(width: 1600, cardCount: 0) == 1)
    }

    @Test func aColumnFillsUpBeforeTheNextOneStarts() {
        #expect(HADashboardMasonry.columns(sizes: [2, 2, 2, 2], count: 2) == [[0, 1, 2], [3]])
    }

    @Test func fullColumnsTakeTurnsByHeight() {
        #expect(HADashboardMasonry.columns(sizes: [7, 5, 3, 1, 4], count: 2) == [[0, 3, 4], [1, 2]])
    }

    @Test func aColumnNothingFellInIsLeftOut() {
        #expect(HADashboardMasonry.columns(sizes: [1, 1], count: 2) == [[0, 1]])
        #expect(HADashboardMasonry.columns(sizes: [], count: 1).isEmpty)
    }

    @MainActor
    @Test func aCardCountsAsTallAsInTheFrontend() {
        func size(_ yaml: String, hasKeypad: Bool = false) -> Double {
            DashboardPreviewFixtures.card(yaml: yaml).masonrySize { _ in hasKeypad }
        }
        #expect(size("type: tile\nentity: light.ceiling") == 1)
        #expect(size("type: tile\nentity: light.ceiling\nvertical: true") == 2)
        #expect(size("type: thermostat\nentity: climate.living") == 7)
        #expect(size("type: alarm-panel\nentity: alarm_control_panel.home") == 4)
        #expect(size("type: alarm-panel\nentity: alarm_control_panel.home", hasKeypad: true) == 10)
        #expect(size("type: entities\ntitle: Room\nentities: [light.ceiling, switch.fan]") == 4)
        #expect(size("type: entities\nentities: [light.ceiling, switch.fan]") == 2)
        #expect(size("type: glance\ntitle: Room\nentities: [light.ceiling, switch.fan]") == 5)
        #expect(size("type: markdown\ncontent: Hello") == 1)
        #expect(size("type: map\nentities: [zone.home]") == 7)
        #expect(size("type: map\nentities: [zone.home]\naspect_ratio: 100%") == 5)
        #expect(size("type: sensor\nentity: sensor.outside") == 2)
        #expect(size("type: sensor\nentity: sensor.outside\ngraph: line") == 5)
        #expect(size("type: entity\nentity: sensor.outside\nfooter:\n  type: graph\n  entity: sensor.outside") == 5)
    }

    /// The columns the frontend was seen to make of the same cards.
    @MainActor
    @Test(arguments: [
        (2, [[0, 1, 4, 6, 9, 10], [2, 3, 5, 7, 8, 11]]),
        (3, [[0, 1, 7, 9], [2, 4, 6, 10], [3, 5, 8, 11]]),
    ])
    func aDashboardFallsInTheFrontendsColumns(count: Int, expected: [[Int]]) {
        let sizes = Self.dashboard.map { yaml in
            DashboardPreviewFixtures.card(yaml: yaml).masonrySize { _ in false }
        }
        #expect(HADashboardMasonry.columns(sizes: sizes, count: count) == expected)
    }

    private static let dashboard = [
        "type: weather-forecast\nentity: weather.home\nforecast_type: daily",
        "type: entities\ntitle: Room\nentities: [light.a, light.b, cover.c, switch.d, sensor.e]",
        "type: glance\ntitle: Glance\nentities: [light.a, light.b, cover.c, switch.d, sensor.e]",
        "type: thermostat\nentity: climate.living",
        "type: light\nentity: light.a",
        "type: horizontal-stack\ncards:\n  - type: button\n    entity: light.a\n  - type: button\n    entity: light.b",
        "type: sensor\nentity: sensor.e\ngraph: line",
        "type: media-control\nentity: media_player.living",
        "type: gauge\nentity: sensor.e",
        "type: markdown\ntitle: Notes\ncontent: |-\n  Bins go out.\n\n  - Paper\n  - Glass",
        "type: entity\nentity: sensor.e",
        "type: tile\nentity: light.a\nfeatures:\n  - type: light-brightness",
    ]
}
#endif
