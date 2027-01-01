import SwiftUI

/// The colour a light is shown in when it has one of its own: the frontend's adjustment of
/// `rgb_color` in `hui-tile-card`, which keeps a pale light readable on a white card.
enum LightDisplayColor {
    /// Below this saturation a colour is too pale to tell from the card.
    private static let minimumSaturation = 0.4
    /// Below this one it is white, and is shown as a light grey instead.
    private static let whiteSaturation = 0.1
    private static let whiteValue = 225.0

    /// - Parameter rgb: the light's `rgb_color` attribute as the server sends it.
    static func color(rgb: Any?) -> Color? {
        color(rgb: (rgb as? [NSNumber])?.map(\.doubleValue))
    }

    /// - Parameter components: red, green and blue from 0 to 255.
    static func color(rgb components: [Double]?) -> Color? {
        guard let components, components.count == 3 else {
            return nil
        }
        var (hue, saturation, value) = hsv(red: components[0], green: components[1], blue: components[2])
        if saturation < minimumSaturation {
            if saturation < whiteSaturation {
                value = whiteValue
            } else {
                saturation = minimumSaturation
            }
        }
        let channel = { (offset: Double) -> Double in
            let position = (offset + hue / 60).truncatingRemainder(dividingBy: 6)
            return value - value * saturation * max(min(position, 4 - position, 1), 0)
        }
        return Color(red: channel(5) / 255, green: channel(3) / 255, blue: channel(1) / 255)
    }

    /// The frontend's `rgb2hsv`: hue in degrees, saturation from 0 to 1, value from 0 to 255.
    static func hsv(red: Double, green: Double, blue: Double) -> (hue: Double, saturation: Double, value: Double) {
        let value = max(red, green, blue)
        let chroma = value - min(red, green, blue)
        var hue = 0.0
        if chroma != 0 {
            if value == red {
                hue = (green - blue) / chroma
            } else if value == green {
                hue = 2 + (blue - red) / chroma
            } else {
                hue = 4 + (red - green) / chroma
            }
        }
        return (60 * (hue < 0 ? hue + 6 : hue), value == 0 ? 0 : chroma / value, value)
    }
}
