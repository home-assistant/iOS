import SwiftUI

/// A colour a light can be set to with one tap: the frontend's `LightColor`, in the two forms its
/// default favourites take.
enum LightFavoriteColor: Hashable {
    /// A white, by its temperature in kelvin.
    case temperature(kelvin: Int)
    /// A colour, each channel from 0 to 255.
    case rgb(red: Int, green: Int, blue: Int)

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

    private static func kelvins(in range: ClosedRange<Double>) -> [Int] {
        let step = (range.upperBound - range.lowerBound) / Double(temperatureCount - 1)
        return (0 ..< temperatureCount).map { Int((range.lowerBound + step * Double($0)).rounded()) }
    }

    /// The colour's channels, each from 0 to 255.
    var channels: (red: Int, green: Int, blue: Int) {
        switch self {
        case let .temperature(kelvin):
            HAColorTemperature.rgb(kelvin: Double(kelvin))
        case let .rgb(red, green, blue):
            (red, green, blue)
        }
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
        }
    }

    /// Tells the favourites of one light apart.
    var id: String {
        switch self {
        case let .temperature(kelvin): "kelvin-\(kelvin)"
        case let .rgb(red, green, blue): "rgb-\(red)-\(green)-\(blue)"
        }
    }
}
