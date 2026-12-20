import Foundation

/// The colours the temperature forecast is painted in, from cold blue to hot red: the frontend's
/// `card-features/common/temperature-palette.ts`.
public enum TemperaturePalette {
    /// The temperature, in °C, the first colour stands for; each next colour is a degree warmer.
    private static let minimum = -6.0

    /// The frontend's `PALETTE_HEX`, from −6 °C to 42 °C.
    private static let colors: [UInt32] = [
        0x249DF2, 0x239DEC, 0x239FEC, 0x23A3EB, 0x23A6EB, 0x23A9E9, 0x22ABE6, 0x22AEE4, 0x22B1E0, 0x21B1DD,
        0x23B6DA, 0x28B8D6, 0x2ABDD3, 0x2FBFCF, 0x34C4CC, 0x36C6C9, 0x43C9C0, 0x59C9B3, 0x6FC9A3, 0x82C992,
        0x98C985, 0xA8C977, 0xB9C762, 0xC7C74D, 0xD1BE31, 0xDBB921, 0xE6BA22, 0xECC123, 0xECBA23, 0xEEB424,
        0xECAA23, 0xECA023, 0xEC9723, 0xEC8F23, 0xEC8523, 0xEC7C23, 0xEE7F24, 0xE67122, 0xDF6321, 0xDF5B21,
        0xDD5421, 0xDB4C21, 0xDB4121, 0xDB3721, 0xD62F20, 0xCC301F, 0xC22A1D, 0xCA2D1E, 0xC82C1D,
    ]

    private static var maximum: Double {
        minimum + Double(colors.count - 1)
    }

    /// The colour of a temperature in °C, between the two it falls between: `paletteAt`.
    static func rgb(celsius: Double) -> (red: Double, green: Double, blue: Double) {
        let index = min(max(celsius, minimum), maximum) - minimum
        let lower = Int(index.rounded(.down))
        let upper = min(lower + 1, colors.count - 1)
        let fraction = index - Double(lower)
        func channel(_ shift: UInt32) -> Double {
            let first = Double((colors[lower] >> shift) & 0xFF)
            let second = Double((colors[upper] >> shift) & 0xFF)
            return first + (second - first) * fraction
        }
        return (channel(16), channel(8), channel(0))
    }

    /// A colour as `#rrggbb`, each channel rounded: the frontend's `rgb2hex`.
    static func hex(_ rgb: (red: Double, green: Double, blue: Double)) -> String {
        let channels = [rgb.red, rgb.green, rgb.blue].map { Int(min(max($0, 0), 255).rounded()) }
        return String(format: "#%02x%02x%02x", channels[0], channels[1], channels[2])
    }

    /// The colours from `high` at the top to `low` at the bottom, evenly spaced:
    /// `getAbsoluteGradient`.
    public static func absoluteGradient(low: Double, high: Double, count: Int = 5) -> [String] {
        stops(low: low, high: high, count: count) { $0 }
    }

    /// The colours of one day's range, from `high` at the top to `low` at the bottom, drawn closer
    /// together for a cool day than for a warm one: `getRelativeGradient`.
    public static func relativeGradient(low: Double, high: Double, count: Int = 5) -> [String] {
        let middle = (low + high) / 2
        let compression = min(max(-0.15 + 0.025 * middle, 0.05), 1)
        return stops(low: low, high: high, count: count) { middle + compression * ($0 - middle) }
    }

    private static func stops(
        low: Double,
        high: Double,
        count: Int,
        effective: (Double) -> Double
    ) -> [String] {
        (0 ..< count).map { index in
            let offset = Double(index) / Double(count - 1)
            return hex(rgb(celsius: effective(high + offset * (low - high))))
        }
    }
}
