import HAKit
@testable import Shared
import Testing

/// When a watch row opens the entity's screen from its body, because the screen can do more than
/// the row's tap.
struct HAEntityWatchControlsTests {
    private func entity(_ entityId: String, _ attributes: [String: Any] = [:]) throws -> HAEntity {
        try HAEntity(
            entityId: entityId,
            state: "on",
            lastChanged: Date(timeIntervalSince1970: 0),
            lastUpdated: Date(timeIntervalSince1970: 0),
            attributes: attributes,
            context: .init(id: "", userId: "", parentId: "")
        )
    }

    @Test func anEntityThatOnlyTurnsOnAndOffHasNoControls() throws {
        let light = try entity("light.porch", ["supported_color_modes": ["onoff"]])
        let cover = try entity("cover.gate", ["supported_features": 3])
        let fan = try entity("fan.attic", ["supported_features": 0])
        let valve = try entity("valve.gas", ["supported_features": 3])
        let plug = try entity("switch.plug")
        #expect(!light.hasWatchControls)
        #expect(!cover.hasWatchControls)
        #expect(!fan.hasWatchControls)
        #expect(!valve.hasWatchControls)
        #expect(!plug.hasWatchControls)
    }

    @Test func anEntityWithALevelHasControls() throws {
        let light = try entity("light.living_room", ["supported_color_modes": ["brightness"]])
        let cover = try entity("cover.blind", ["supported_features": 15])
        let fan = try entity("fan.bedroom", ["supported_features": 1])
        let humidifier = try entity("humidifier.bedroom")
        #expect(light.hasWatchControls)
        #expect(cover.hasWatchControls)
        #expect(fan.hasWatchControls)
        #expect(humidifier.hasWatchControls)
    }

    @Test func aValveThatCanBePositionedOrStoppedHasControls() throws {
        let positioned = try entity("valve.garden", ["supported_features": 7])
        let stoppable = try entity("valve.main", ["supported_features": 11])
        #expect(positioned.hasWatchControls)
        #expect(stoppable.hasWatchControls)
    }
}
