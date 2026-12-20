@testable import HADashboardRuntime
import HAKit
import Testing

/// Where a picture glance card's picture comes from.
struct PictureGlanceImageTests {
    @Test func aCameraWinsThenThePictureOfTheStateThenAnImageEntityThenTheCardsOwn() throws {
        let light = try #require(Fixtures.entity("light.porch", "on"))
        let camera = HADashboardPictureGlanceCard(value: [
            "camera_image": "camera.door", "image": "/local/a.png", "entities": [],
        ])
        #expect(PictureGlanceImage
            .source(of: camera, entity: nil, imageEntity: nil) == .camera(entityId: "camera.door"))

        let byState = HADashboardPictureGlanceCard(value: [
            "entity": "light.porch",
            "image": "/local/default.png",
            "state_image": ["on": "/local/on.png", "off": "/local/off.png"],
            "entities": [],
        ])
        #expect(PictureGlanceImage.source(of: byState, entity: light, imageEntity: nil) == .serverPath("/local/on.png"))

        let fromEntity = HADashboardPictureGlanceCard(value: [
            "image_entity": "image.garden", "entities": [],
        ])
        let picture = try #require(Fixtures.entity(
            "image.garden",
            "2026-12-20",
            ["entity_picture": "/api/image_proxy/x"]
        ))
        #expect(PictureGlanceImage.source(of: fromEntity, entity: nil, imageEntity: picture) == .serverPath(
            "/api/image_proxy/x"
        ))

        let own = HADashboardPictureGlanceCard(value: ["image": "/local/a.png", "entities": []])
        #expect(PictureGlanceImage.source(of: own, entity: nil, imageEntity: nil) == .serverPath("/local/a.png"))
    }
}
