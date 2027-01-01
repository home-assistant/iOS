#if os(tvOS)
@testable import HADashboardTVKit
import Testing

@MainActor
struct TVFeaturedAreaTests {
    private func heading(_ name: String) -> HADashboardValue {
        ["type": "heading", "heading": .string(name)]
    }

    private func tiles(_ domain: String, _ count: Int) -> [HADashboardValue] {
        (0 ..< count).map { ["type": "tile", "entity": .string("\(domain).\($0)")] }
    }

    private func area(_ cards: [HADashboardValue]) -> TVFeaturedArea {
        TVFeaturedArea(
            name: "Living room",
            icon: "mdi:sofa",
            path: "areas-living_room",
            view: HADashboardParser.view(from: ["type": "sections", "sections": [["cards": .array(cards)]]])
        )
    }

    private func entities(_ area: TVFeaturedArea) -> [String] {
        area.cards(in: TVDashboardPreviewFixtures.context.conditionContext(viewColumns: 4))
            .compactMap { $0.raw["entity"]?.stringValue }
    }

    @Test func takesTwoRowsAtMost() {
        #expect(entities(area(tiles("light", 20))).count == 8)
    }

    /// Tiles can be wider than a quarter of the screen.
    @Test func wideTilesTakeTheirRoom() {
        let wide = (0 ..< 9).map { index -> HADashboardValue in
            ["type": "tile", "entity": .string("light.\(index)"), "grid_options": ["columns": 12]]
        }
        #expect(entities(area(wide)).count == 4)
    }

    @Test func aRoomFullOfLightsShowsMoreThanLights() {
        let cards = [heading("Lights")] + tiles("light", 10) + [heading("Climate")] + tiles("climate", 1)
            + [heading("Covers")] + tiles("cover", 2)
        #expect(entities(area(cards)) == [
            "light.0", "light.1", "light.2", "light.3", "light.4", "climate.0", "cover.0", "cover.1",
        ])
    }

    /// A camera's picture is taller than a row, which would be more than two of them.
    @Test func whatIsTallerThanATileIsLeftToTheAreasPage() {
        let cards = [["type": "picture-entity", "entity": "camera.door"]] + tiles("light", 1)
        #expect(entities(area(cards)) == ["light.0"])
    }

    @Test func itsHeadingLeadsToTheAreasPage() throws {
        let cards = area(tiles("light", 1))
            .cards(in: TVDashboardPreviewFixtures.context.conditionContext(viewColumns: 4))
        let first = try #require(cards.first)
        #expect(first.isHeading)
        #expect(first.raw["heading"]?.stringValue == "Living room")
        #expect(first.raw["tap_action"]?["navigation_path"]?.stringValue == "areas-living_room")
    }

    @Test func anAreaWithNothingInItIsNotThere() {
        let cards = area([heading("Lights")])
            .cards(in: TVDashboardPreviewFixtures.context.conditionContext(viewColumns: 4))
        #expect(cards.isEmpty)
    }
}
#endif
