import HAKit
import SwiftUI

/// A colour a light can be set to with one tap: the frontend's `LightColor`, in each of the forms
/// a saved favourite can take.
enum LightFavoriteColor: Hashable {
    /// A white, by its temperature in kelvin.
    case temperature(kelvin: Int)
    /// A colour, each channel from 0 to 255.
    case rgb(red: Int, green: Int, blue: Int)
    /// A colour by its hue (0 to 360) and saturation (0 to 100).
    case hs(hue: Double, saturation: Double)
    /// A colour with a white channel, each from 0 to 255.
    case rgbw(red: Int, green: Int, blue: Int, white: Int)
    /// A colour with a cold and a warm white channel, each from 0 to 255, on a light whose whites
    /// span `kelvinRange`.
    case rgbww(red: Int, green: Int, blue: Int, coldWhite: Int, warmWhite: Int, kelvinRange: ClosedRange<Double>)

    /// How many whites a light's default favourites have: the frontend's `COLOR_TEMP_COUNT`.
    private static let temperatureCount = 4
    /// The range of whites offered to a light that has colours but no white of its own.
    private static let colorKelvinRange = 2000.0 ... 6500.0
    /// The luminance over which a colour is too pale to show without an outline.
    private static let paleLuminance = 0.8

    /// The colours every light with colours is offered: the frontend's `DEFAULT_COLORED_COLORS`.
    static let colored: [LightFavoriteColor] = [
        .rgb(red: 127, green: 172, blue: 255),
        .rgb(red: 215, green: 150, blue: 255),
        .rgb(red: 255, green: 158, blue: 243),
        .rgb(red: 255, green: 110, blue: 84),
    ]

    /// The favourites of a light that has saved none: the frontend's
    /// `computeDefaultFavoriteColors`. Four whites across the light's range, as temperatures for
    /// a light that has them and as colours for one that only has colours, then four colours.
    static func defaults(
        supportsColorTemperature: Bool,
        supportsColor: Bool,
        kelvinRange: ClosedRange<Double>
    ) -> [LightFavoriteColor] {
        var colors: [LightFavoriteColor] = []
        if supportsColorTemperature {
            colors += kelvins(in: kelvinRange).map { .temperature(kelvin: $0) }
        } else if supportsColor {
            colors += kelvins(in: colorKelvinRange).map { kelvin in
                let rgb = HAColorTemperature.rgb(kelvin: Double(kelvin))
                return .rgb(red: rgb.red, green: rgb.green, blue: rgb.blue)
            }
        }
        if supportsColor {
            colors += colored
        }
        return colors
    }

    /// The favourites a light offers (`hui-light-color-favorites-card-feature`): the ones saved in
    /// its registry entry, else the defaults for what it can do. A light the registry does not
    /// know, such as a group of lights standing in for one, has none.
    ///
    /// - Parameter entry: the light's registry entry, as `config/entity_registry/get` gives it.
    static func favorites(entry: HADashboardValue?, light: HAEntity) -> [LightFavoriteColor] {
        guard let entry, entry.objectValue != nil else {
            return []
        }
        let kelvinRange = LightColorRules.kelvinRange(light)
        if let saved = entry["options"]?["light"]?["favorite_colors"]?.arrayValue {
            return saved.compactMap { LightFavoriteColor(value: $0, kelvinRange: kelvinRange) }
        }
        return defaults(
            supportsColorTemperature: LightColorRules.supportsColorTemperature(light),
            supportsColor: LightColorRules.supportsColor(light),
            kelvinRange: kelvinRange
        )
    }

    /// A saved favourite, in whichever of its forms it was saved.
    init?(value: HADashboardValue, kelvinRange: ClosedRange<Double>) {
        func channels(_ key: String, count: Int) -> [Int]? {
            let numbers = value[key]?.arrayValue?.compactMap(\.doubleValue).map { Int($0.rounded()) }
            return numbers?.count == count ? numbers : nil
        }
        if let kelvin = value["color_temp_kelvin"]?.doubleValue {
            self = .temperature(kelvin: Int(kelvin.rounded()))
        } else if let hs = value["hs_color"]?.arrayValue?.compactMap(\.doubleValue), hs.count == 2 {
            self = .hs(hue: hs[0], saturation: hs[1])
        } else if let rgb = channels("rgb_color", count: 3) {
            self = .rgb(red: rgb[0], green: rgb[1], blue: rgb[2])
        } else if let rgbw = channels("rgbw_color", count: 4) {
            self = .rgbw(red: rgbw[0], green: rgbw[1], blue: rgbw[2], white: rgbw[3])
        } else if let rgbww = channels("rgbww_color", count: 5) {
            self = .rgbww(
                red: rgbww[0], green: rgbww[1], blue: rgbww[2], coldWhite: rgbww[3], warmWhite: rgbww[4],
                kelvinRange: kelvinRange
            )
        } else {
            return nil
        }
    }

    private static func kelvins(in range: ClosedRange<Double>) -> [Int] {
        let step = (range.upperBound - range.lowerBound) / Double(temperatureCount - 1)
        return (0 ..< temperatureCount).map { Int((range.lowerBound + step * Double($0)).rounded()) }
    }

    /// The colour's channels, each from 0 to 255: what `ha-favorite-color-button` paints.
    var channels: (red: Int, green: Int, blue: Int) {
        switch self {
        case let .temperature(kelvin):
            return HAColorTemperature.rgb(kelvin: Double(kelvin))
        case let .rgb(red, green, blue):
            return (red, green, blue)
        case let .hs(hue, saturation):
            // `hs2rgb`: the colour at full value.
            func channel(_ offset: Double) -> Int {
                let position = (offset + hue / 60).truncatingRemainder(dividingBy: 6)
                let value = 255 - 255 * saturation / 100 * max(min(position, 4 - position, 1), 0)
                return Int(value.rounded())
            }
            return (channel(5), channel(3), channel(1))
        case let .rgbw(red, green, blue, white):
            // `rgbw2rgb`: the white added to each channel, scaled back to the brightest input.
            return Self.scaled(
                [red + white, green + white, blue + white].map(Double.init),
                toMaximumOf: [red, green, blue, white]
            )
        case let .rgbww(red, green, blue, coldWhite, warmWhite, kelvinRange):
            // `rgbww2rgb`: the whites mixed to their temperature on the light's range, then added.
            func mired(_ kelvin: Double) -> Double {
                kelvin == 0 ? 1_000_000 : (1_000_000 / kelvin).rounded(.down)
            }
            let maxMired = mired(kelvinRange.lowerBound)
            let minMired = mired(kelvinRange.upperBound)
            let whites = Double(coldWhite + warmWhite)
            let ratio = whites == 0 ? 0.5 : Double(warmWhite) / whites
            let whiteMired = minMired + ratio * (maxMired - minMired)
            let white = HAColorTemperature.rgb(kelvin: whiteMired == 0 ? 0 : mired(whiteMired))
            let level = Double(max(coldWhite, warmWhite)) / 255
            return Self.scaled(
                [
                    Double(red) + Double(white.red) * level,
                    Double(green) + Double(white.green) * level,
                    Double(blue) + Double(white.blue) * level,
                ],
                toMaximumOf: [red, green, blue, coldWhite, warmWhite]
            )
        }
    }

    /// The channels scaled so the brightest is as bright as the brightest input: `matchMaxScale`.
    private static func scaled(_ output: [Double], toMaximumOf input: [Int]) -> (red: Int, green: Int, blue: Int) {
        let maxOutput = output.max() ?? 0
        let factor = maxOutput == 0 ? 0 : Double(input.max() ?? 0) / maxOutput
        let channels = output.map { Int(($0 * factor).rounded()) }
        return (channels[0], channels[1], channels[2])
    }

    var color: Color {
        let channels = channels
        return Color(
            red: Double(channels.red) / 255,
            green: Double(channels.green) / 255,
            blue: Double(channels.blue) / 255
        )
    }

    /// Whether the colour needs an outline to show on a white dialog: its luminance, as WCAG
    /// measures it, is over 0.8.
    var isPale: Bool {
        let channels = channels
        let linear = [channels.red, channels.green, channels.blue].map { channel -> Double in
            let value = Double(channel) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2] > Self.paleLuminance
    }

    /// What `light.turn_on` is sent to set the light to this colour.
    var serviceData: [String: HADashboardValue] {
        switch self {
        case let .temperature(kelvin):
            ["color_temp_kelvin": .number(Double(kelvin))]
        case let .rgb(red, green, blue):
            ["rgb_color": .array([.number(Double(red)), .number(Double(green)), .number(Double(blue))])]
        case let .hs(hue, saturation):
            ["hs_color": .array([.number(hue), .number(saturation)])]
        case let .rgbw(red, green, blue, white):
            ["rgbw_color": .array([red, green, blue, white].map { .number(Double($0)) })]
        case let .rgbww(red, green, blue, coldWhite, warmWhite, _):
            ["rgbww_color": .array([red, green, blue, coldWhite, warmWhite].map { .number(Double($0)) })]
        }
    }

    /// Tells the favourites of one light apart.
    var id: String {
        switch self {
        case let .temperature(kelvin): "kelvin-\(kelvin)"
        case let .rgb(red, green, blue): "rgb-\(red)-\(green)-\(blue)"
        case let .hs(hue, saturation): "hs-\(hue)-\(saturation)"
        case let .rgbw(red, green, blue, white): "rgbw-\(red)-\(green)-\(blue)-\(white)"
        case let .rgbww(red, green, blue, coldWhite, warmWhite, _):
            "rgbww-\(red)-\(green)-\(blue)-\(coldWhite)-\(warmWhite)"
        }
    }
}
