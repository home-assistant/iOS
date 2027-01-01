import HAKit

/// The colours picked for a light's favourites, and what each is written as.
extension LightFavoriteColor {
    /// The colour a light has, to start a new favourite from: `_computeInitialColor` of the
    /// frontend's colour picker. None for a light that is off or says none.
    init?(current light: HAEntity) {
        let attributes = DashboardEntityAttributes(light)
        guard let mode = attributes.string("color_mode").map(LightColorMode.init(mode:)) else {
            return nil
        }
        let keys: [String] = switch mode {
        case .colorTemperature: ["color_temp_kelvin"]
        case .xy: ["hs_color", "rgb_color"]
        case .hs, .rgb, .rgbw, .rgbww: ["\(mode.rawValue)_color"]
        case .onOff, .brightness, .white, .unknown: []
        }
        let range = LightColorRules.kelvinRange(light)
        for key in keys {
            guard let value = light.attributes.dictionary[key],
                  let color = Self(value: .object([key: HADashboardValue(any: value)]), kelvinRange: range) else {
                continue
            }
            self = color
            return
        }
        return nil
    }

    /// A colour of the wheel in the form the light is sent it: its channels for a light with
    /// channels, with the white ones it has now, else its hue and saturation.
    ///
    /// - Parameters:
    ///   - hue: From 0 to 360.
    ///   - saturation: From 0 to 1.
    init(hue: Double, saturation: Double, for light: HAEntity) {
        let hs = Self.hs(hue: hue, saturation: saturation * 100)
        let modes = LightColorMode.modes(from: light.attributes.dictionary["supported_color_modes"])
        let channels = hs.channels
        let attributes = DashboardEntityAttributes(light)
        func whites(_ key: String, count: Int) -> [Int] {
            let current = attributes.numbers(key)
            return current.count == count + 3
                ? current.suffix(count).map { Int($0.rounded()) }
                : Array(repeating: 0, count: count)
        }
        if modes.contains(.rgbww) {
            let whites = whites("rgbww_color", count: 2)
            self = .rgbww(
                red: channels.red,
                green: channels.green,
                blue: channels.blue,
                coldWhite: whites[0],
                warmWhite: whites[1],
                kelvinRange: LightColorRules.kelvinRange(light)
            )
        } else if modes.contains(.rgbw) {
            self = .rgbw(
                red: channels.red,
                green: channels.green,
                blue: channels.blue,
                white: whites("rgbw_color", count: 1)[0]
            )
        } else if modes.contains(.rgb) {
            self = .rgb(red: channels.red, green: channels.green, blue: channels.blue)
        } else {
            self = hs
        }
    }

    /// Where the colour is on the wheel: its hue (0 to 360) and saturation (0 to 1), the white
    /// channels aside.
    var hueAndSaturation: (hue: Double, saturation: Double) {
        if case let .hs(hue, saturation) = self {
            return (hue, saturation / 100)
        }
        let rgb: (red: Int, green: Int, blue: Int) = switch self {
        case let .rgb(red, green, blue), let .rgbw(red, green, blue, _), let .rgbww(red, green, blue, _, _, _):
            (red, green, blue)
        case .temperature, .hs:
            channels
        }
        let hsv = LightDisplayColor.hsv(red: Double(rgb.red), green: Double(rgb.green), blue: Double(rgb.blue))
        return (hsv.hue, hsv.saturation)
    }

    /// The colour in words: a white by its temperature, any other by the code of what is painted.
    var text: String {
        if case let .temperature(kelvin) = self {
            return "\(kelvin) K"
        }
        let channels = channels
        return "#" + [channels.red, channels.green, channels.blue]
            .map { channel in
                let digits = String(min(max(channel, 0), 255), radix: 16, uppercase: true)
                return digits.count == 1 ? "0\(digits)" : digits
            }
            .joined()
    }
}
