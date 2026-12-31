import CoreGraphics
@testable import HomeAssistant
import Testing

struct WidgetPictureElementsControlTests {
    private static func toggles(_ entityId: String, _ action: WidgetPictureElementsControlAction) -> Bool {
        WidgetPictureElementsControl(id: "1", entityId: entityId, position: .zero, action: action).togglesInPlace
    }

    @Test(arguments: ["light.a", "switch.a"])
    func lightsAndSwitchesToggleWhenTheCardTogglesThem(entityId: String) {
        #expect(Self.toggles(entityId, .toggle))
        #expect(!Self.toggles(entityId, .openEntity))
        #expect(!Self.toggles(entityId, .other))
        #expect(!Self.toggles(entityId, .unknown))
    }

    @Test(arguments: [
        "lock.a", "cover.a", "fan.a", "climate.a", "media_player.a", "input_boolean.a", "script.a", "nothing.a",
    ])
    func everythingElseOpensTheApp(entityId: String) {
        #expect(!Self.toggles(entityId, .toggle))
    }
}
