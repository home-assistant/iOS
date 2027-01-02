import CoreGraphics
@testable import HomeAssistant
import SwiftUI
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

    /// The disc of a light that is on has the light's own color.
    @Test func aNumberStandsOutOnADiscOfAnyColor() {
        #expect(WidgetPictureElementsNumberView.ink(on: .yellow) == .black)
        #expect(WidgetPictureElementsNumberView.ink(on: .white) == .black)
        #expect(WidgetPictureElementsNumberView.ink(on: Color(red: 0, green: 0, blue: 1)) == .white)
        #expect(WidgetPictureElementsNumberView.ink(on: Color(red: 0.4, green: 0, blue: 0.5)) == .white)
    }
}
