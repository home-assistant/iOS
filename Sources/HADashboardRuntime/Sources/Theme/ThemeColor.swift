import Foundation

/// A colour a theme variable resolves to, in sRGB: each channel 0–255 and the opacity 0–1. What
/// draws it turns it into its own kind of colour.
public struct ThemeColor: Equatable, Hashable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    /// Reads a CSS colour: `#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb(…)`, `rgba(…)`,
    /// `transparent` or a basic colour name. `nil` for anything else, a `var()` among them.
    public init?(css: String) {
        let value = css.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if value.hasPrefix("#") {
            self.init(hex: value)
        } else if value.hasPrefix("rgb") {
            self.init(function: value)
        } else if value == "transparent" {
            self.init(red: 0, green: 0, blue: 0, alpha: 0)
        } else if let named = Self.named[value] {
            self = named
        } else {
            return nil
        }
    }

    private init?(hex: String) {
        var digits = String(hex.dropFirst())
        if digits.count == 3 || digits.count == 4 {
            digits = digits.map { "\($0)\($0)" }.joined()
        }
        guard digits.count == 6 || digits.count == 8, let number = UInt64(digits, radix: 16) else {
            return nil
        }
        let hasAlpha = digits.count == 8
        let shift: UInt64 = hasAlpha ? 8 : 0
        self.init(
            red: Double((number >> (16 + shift)) & 0xFF),
            green: Double((number >> (8 + shift)) & 0xFF),
            blue: Double((number >> shift) & 0xFF),
            alpha: hasAlpha ? Double(number & 0xFF) / 255 : 1
        )
    }

    /// `rgb(r, g, b)`, `rgba(r, g, b, a)` and their space-separated forms, `rgb(r g b / a)`.
    private init?(function: String) {
        guard let open = function.firstIndex(of: "("), function.hasSuffix(")") else {
            return nil
        }
        let inner = function[function.index(after: open) ..< function.index(before: function.endIndex)]
        let parts = inner
            .replacingOccurrences(of: "/", with: " ")
            .replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
        guard parts.count == 3 || parts.count == 4 else {
            return nil
        }
        func channel(_ text: String) -> Double? {
            text.hasSuffix("%") ? Double(text.dropLast()).map { $0 / 100 * 255 } : Double(text)
        }
        guard let red = channel(parts[0]), let green = channel(parts[1]), let blue = channel(parts[2]) else {
            return nil
        }
        var alpha = 1.0
        if parts.count == 4 {
            guard let value = parts[3].hasSuffix("%") ? Double(parts[3].dropLast()).map({ $0 / 100 })
                : Double(parts[3]) else {
                return nil
            }
            alpha = value
        }
        self.init(
            red: min(max(red, 0), 255),
            green: min(max(green, 0), 255),
            blue: min(max(blue, 0), 255),
            alpha: min(max(alpha, 0), 1)
        )
    }

    /// `#rrggbb`, the opacity left out.
    public var hex: String {
        func component(_ value: Double) -> String {
            let byte = Int(min(max(value, 0), 255).rounded())
            return byte < 16 ? "0" + String(byte, radix: 16) : String(byte, radix: 16)
        }
        return "#" + component(red) + component(green) + component(blue)
    }

    /// The channels as a theme's `rgb-` variables write them: `"r, g, b"`.
    public var rgbTriplet: String {
        [red, green, blue].map { String(Int($0.rounded())) }.joined(separator: ", ")
    }

    /// The CSS basic colours, and the few more themes tend to name.
    private static let named: [String: ThemeColor] = [
        "black": .init(red: 0, green: 0, blue: 0),
        "white": .init(red: 255, green: 255, blue: 255),
        "red": .init(red: 255, green: 0, blue: 0),
        "green": .init(red: 0, green: 128, blue: 0),
        "lime": .init(red: 0, green: 255, blue: 0),
        "blue": .init(red: 0, green: 0, blue: 255),
        "yellow": .init(red: 255, green: 255, blue: 0),
        "cyan": .init(red: 0, green: 255, blue: 255),
        "aqua": .init(red: 0, green: 255, blue: 255),
        "magenta": .init(red: 255, green: 0, blue: 255),
        "fuchsia": .init(red: 255, green: 0, blue: 255),
        "silver": .init(red: 192, green: 192, blue: 192),
        "gray": .init(red: 128, green: 128, blue: 128),
        "grey": .init(red: 128, green: 128, blue: 128),
        "maroon": .init(red: 128, green: 0, blue: 0),
        "olive": .init(red: 128, green: 128, blue: 0),
        "purple": .init(red: 128, green: 0, blue: 128),
        "teal": .init(red: 0, green: 128, blue: 128),
        "navy": .init(red: 0, green: 0, blue: 128),
        "orange": .init(red: 255, green: 165, blue: 0),
        "pink": .init(red: 255, green: 192, blue: 203),
        "brown": .init(red: 165, green: 42, blue: 42),
        "gold": .init(red: 255, green: 215, blue: 0),
        "indigo": .init(red: 75, green: 0, blue: 130),
        "violet": .init(red: 238, green: 130, blue: 238),
        "darkgray": .init(red: 169, green: 169, blue: 169),
        "darkgrey": .init(red: 169, green: 169, blue: 169),
        "lightgray": .init(red: 211, green: 211, blue: 211),
        "lightgrey": .init(red: 211, green: 211, blue: 211),
        "dimgray": .init(red: 105, green: 105, blue: 105),
        "dimgrey": .init(red: 105, green: 105, blue: 105),
        "whitesmoke": .init(red: 245, green: 245, blue: 245),
    ]
}
