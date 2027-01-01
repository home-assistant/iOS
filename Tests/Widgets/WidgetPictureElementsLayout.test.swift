import CoreGraphics
import Foundation
@testable import HomeAssistant
import Shared
import Testing

struct WidgetPictureElementsLayoutTests {
    private static func layout(
        elements: [[String: Any]],
        image: Any = "/local/plan.png"
    ) -> WidgetPictureElementsLayout? {
        .init(card: .init(value: .init(any: ["type": "picture-elements", "image": image, "elements": elements])))
    }

    private static func icon(_ entity: String, tapAction: [String: Any]?) -> [String: Any] {
        var element: [String: Any] = [
            "type": "state-icon", "entity": entity, "title": "Name", "style": ["left": "25%", "top": "50%"],
        ]
        element["tap_action"] = tapAction
        return element
    }

    @Test func readsIconsAndLayers() throws {
        let layout = try #require(Self.layout(elements: [
            Self.icon("light.kitchen", tapAction: ["action": "toggle"]),
            [
                "type": "image", "entity": "light.kitchen", "image": "data:image/gif;base64,AAAA",
                "state_image": ["on": "/local/lit.png", "off": "data:image/gif;base64,AAAA"],
                "style": ["left": "40%", "top": "60%", "width": "20%", "mix-blend-mode": "lighten", "opacity": "0.4"],
            ],
        ]))
        #expect(layout.imagePath == "/local/plan.png")
        let control = try #require(layout.controls.first)
        #expect(control.position == CGPoint(x: 0.25, y: 0.5))
        #expect(control.name == "Name")
        let layer = try #require(layout.layers.first)
        #expect(layer.width == 0.2)
        #expect(layer.anchor == CGPoint(x: 0.5, y: 0.5))
        #expect(layer.blendMode == "lighten")
        #expect(layer.opacity == 0.4)
        #expect(layer.imagePath(state: "on") == "/local/lit.png")
        #expect(layer.imagePath(state: "off") == nil)
        #expect(layer.imagePath(state: nil) == nil)
    }

    @Test(arguments: [
        (["action": "toggle"], WidgetPictureElementsControlAction.toggle),
        (["action": "more-info"], .openEntity),
        (nil, .openEntity),
        // The widget can't ask, so it must not act either.
        (["action": "toggle", "confirmation": true], .other),
        (["action": "navigate", "navigation_path": "/lovelace"], .other),
    ] as [([String: any Sendable]?, WidgetPictureElementsControlAction)])
    func readsWhatATapDoes(
        tapAction: [String: any Sendable]?,
        expected: WidgetPictureElementsControlAction
    ) throws {
        let layout = try #require(Self.layout(elements: [Self.icon("light.kitchen", tapAction: tapAction)]))
        #expect(layout.controls.map(\.action) == [expected])
    }

    @Test func skipsWhatItCannotShow() throws {
        let layout = try #require(Self.layout(elements: [
            Self.icon("light.kitchen", tapAction: ["action": "none"]),
            ["type": "state-icon", "entity": "light.kitchen", "style": ["left": "10px", "top": "5px"]],
            ["type": "icon", "icon": "mdi:home", "style": ["left": "10%", "top": "5%"]],
            ["type": "image", "entity": "light.kitchen", "image": "/local/a.png", "style": ["left": "1%", "top": "1%"]],
        ]))
        #expect(layout.controls.isEmpty)
        #expect(layout.layers.isEmpty)
    }

    /// An inline picture for a state shows nothing in that state, whatever the other states show.
    @Test func aStateWithAnInlinePictureDoesNotShowTheDefault() throws {
        let layout = try #require(Self.layout(elements: [[
            "type": "image", "entity": "light.kitchen", "image": "/local/lit.png",
            "state_image": ["off": "data:image/gif;base64,AAAA"],
            "style": ["left": "40%", "top": "60%", "width": "20%"],
        ]]))
        let layer = try #require(layout.layers.first)
        #expect(layer.imagePath(state: "off") == nil)
        #expect(layer.imagePath(state: "on") == "/local/lit.png")
        #expect(layer.imagePath(state: nil) == "/local/lit.png")
        // The copy that is kept tells them apart as well.
        let kept = try JSONDecoder().decode(WidgetPictureElementsLayout.self, from: JSONEncoder().encode(layout))
        #expect(kept == layout)
    }

    /// States reach the widget in lowercase, however the card spells them.
    @Test func aStateIsFoundHoweverTheCardSpellsIt() throws {
        let layout = try #require(Self.layout(elements: [[
            "type": "image", "entity": "input_select.mode",
            "state_image": ["Night": "/local/night.png"],
            "style": ["left": "40%", "top": "60%", "width": "20%"],
        ]]))
        #expect(layout.layers.first?.imagePath(state: "night") == "/local/night.png")
    }

    /// The dashboard shows a camera or an entity's picture in place of the still one.
    @Test(arguments: [
        ["camera_image": "camera.door"],
        ["camera_image": "camera.door", "image": "/local/plan.png"],
        ["image_entity": "image.door", "image": "/local/plan.png"],
    ])
    func aCardWithoutAStillPictureHasNoLayout(card: [String: String]) {
        #expect(WidgetPictureElementsLayout(card: .init(value: .init(any: card))) == nil)
    }

    @Test func anUnknownStoredActionIsNotAnError() throws {
        let data = Data(#"["toggle", "from-the-future"]"#.utf8)
        try #expect(JSONDecoder().decode([WidgetPictureElementsControlAction].self, from: data) == [.toggle, .unknown])
    }
}
