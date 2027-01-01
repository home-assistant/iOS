@testable import HADashboardUIKit
import SwiftUI
import Testing

/// The colour a light is shown in when it has one of its own: the frontend's adjustment of
/// `rgb_color`, which keeps a pale light readable on a white card.
struct LightDisplayColorTests {
    // MARK: - A light's own colour

    @Test func aLightWithoutAColourHasNone() {
        #expect(LightDisplayColor.color(rgb: nil) == nil)
        #expect(LightDisplayColor.color(rgb: [255, 0]) == nil)
    }

    @Test func hsvIsTheFrontends() {
        let red = LightDisplayColor.hsv(red: 255, green: 0, blue: 0)
        #expect(red.hue == 0)
        #expect(red.saturation == 1)
        #expect(red.value == 255)
        let blue = LightDisplayColor.hsv(red: 0, green: 0, blue: 255)
        #expect(blue.hue == 240)
        let white = LightDisplayColor.hsv(red: 255, green: 255, blue: 255)
        #expect(white.saturation == 0)
        let black = LightDisplayColor.hsv(red: 0, green: 0, blue: 0)
        #expect(black.saturation == 0)
        #expect(black.value == 0)
    }

    @Test func aSaturatedLightKeepsItsColour() {
        #expect(LightDisplayColor.color(rgb: [255, 0, 0] as [NSNumber]) == Color(red: 1, green: 0, blue: 0))
    }

    @Test func aWhiteLightIsShownAsALightGrey() {
        let grey = 225.0 / 255
        #expect(LightDisplayColor.color(rgb: [255, 255, 255] as [NSNumber]) == Color(
            red: grey,
            green: grey,
            blue: grey
        ))
    }

    @Test func aPaleLightIsMadeSaturatedEnoughToRead() {
        // Saturation 0.2 becomes 0.4: red stays, the other two drop.
        let pale = LightDisplayColor.color(rgb: [255, 204, 204] as [NSNumber])
        #expect(pale == Color(red: 1, green: 0.6, blue: 0.6))
    }
}
