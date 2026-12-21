import Foundation

/// Converts the CSS color values a browser accepts (named colors, hex codes, `rgb()` and `hsl()`) to
/// `#rrggbb`. Alpha is dropped.
public enum CSSColor {
    public static func hex(_ value: String) -> String? {
        let value = value.trimmingCharacters(in: .whitespaces).lowercased()
        if let named = namedColors[value] {
            return named
        }
        if value.hasPrefix("#") {
            return hexCode(value.dropFirst())
        }
        if let components = functionComponents(value, names: ["rgb", "rgba"]) {
            return rgb(components)
        }
        if let components = functionComponents(value, names: ["hsl", "hsla"]) {
            return hsl(components)
        }
        return nil
    }

    private static func hexCode(_ digits: Substring) -> String? {
        guard [3, 4, 6, 8].contains(digits.count), digits.allSatisfy(\.isHexDigit) else { return nil }
        let opaque = digits.count > 4 ? digits.prefix(6) : digits.prefix(3)
        let expanded = opaque.count == 3 ? opaque.map { "\($0)\($0)" }.joined() : String(opaque)
        return "#" + expanded
    }

    private static func functionComponents(_ value: String, names: [String]) -> [String]? {
        guard let name = names.first(where: { value.hasPrefix($0 + "(") }), value.hasSuffix(")") else {
            return nil
        }
        let components = value.dropFirst(name.count + 1).dropLast()
            .split(whereSeparator: { $0 == "," || $0 == "/" || $0 == " " })
            .map(String.init)
        return [3, 4].contains(components.count) ? Array(components.prefix(3)) : nil
    }

    private static func rgb(_ components: [String]) -> String? {
        let channels = components.compactMap { component -> Double? in
            guard component.hasSuffix("%") else { return Double(component) }
            return Double(component.dropLast()).map { $0 * 255 / 100 }
        }
        guard channels.count == 3 else { return nil }
        return hex(red: channels[0], green: channels[1], blue: channels[2])
    }

    private static func hsl(_ components: [String]) -> String? {
        let hue = Double(components[0].replacingOccurrences(of: "deg", with: ""))
        let percentages = components.dropFirst().compactMap { Double($0.replacingOccurrences(of: "%", with: "")) }
        guard let hue, percentages.count == 2 else { return nil }
        let saturation = min(max(percentages[0] / 100, 0), 1)
        let lightness = min(max(percentages[1] / 100, 0), 1)
        let amplitude = saturation * min(lightness, 1 - lightness)
        let channel = { (offset: Double) -> Double in
            let sector = (offset + hue / 30).truncatingRemainder(dividingBy: 12)
            let position = sector < 0 ? sector + 12 : sector
            return (lightness - amplitude * max(-1, min(position - 3, 9 - position, 1))) * 255
        }
        return hex(red: channel(0), green: channel(8), blue: channel(4))
    }

    private static func hex(red: Double, green: Double, blue: Double) -> String {
        "#" + [red, green, blue]
            .map { String(format: "%02x", Int(min(max($0, 0), 255).rounded())) }
            .joined()
    }

    private static let namedColors: [String: String] = [
        "aliceblue": "#f0f8ff", "antiquewhite": "#faebd7", "aqua": "#00ffff", "aquamarine": "#7fffd4",
        "azure": "#f0ffff", "beige": "#f5f5dc", "bisque": "#ffe4c4", "black": "#000000",
        "blanchedalmond": "#ffebcd", "blue": "#0000ff", "blueviolet": "#8a2be2", "brown": "#a52a2a",
        "burlywood": "#deb887", "cadetblue": "#5f9ea0", "chartreuse": "#7fff00", "chocolate": "#d2691e",
        "coral": "#ff7f50", "cornflowerblue": "#6495ed", "cornsilk": "#fff8dc", "crimson": "#dc143c",
        "cyan": "#00ffff", "darkblue": "#00008b", "darkcyan": "#008b8b", "darkgoldenrod": "#b8860b",
        "darkgray": "#a9a9a9", "darkgreen": "#006400", "darkgrey": "#a9a9a9", "darkkhaki": "#bdb76b",
        "darkmagenta": "#8b008b", "darkolivegreen": "#556b2f", "darkorange": "#ff8c00", "darkorchid": "#9932cc",
        "darkred": "#8b0000", "darksalmon": "#e9967a", "darkseagreen": "#8fbc8f", "darkslateblue": "#483d8b",
        "darkslategray": "#2f4f4f", "darkslategrey": "#2f4f4f", "darkturquoise": "#00ced1", "darkviolet": "#9400d3",
        "deeppink": "#ff1493", "deepskyblue": "#00bfff", "dimgray": "#696969", "dimgrey": "#696969",
        "dodgerblue": "#1e90ff", "firebrick": "#b22222", "floralwhite": "#fffaf0", "forestgreen": "#228b22",
        "fuchsia": "#ff00ff", "gainsboro": "#dcdcdc", "ghostwhite": "#f8f8ff", "gold": "#ffd700",
        "goldenrod": "#daa520", "gray": "#808080", "green": "#008000", "greenyellow": "#adff2f", "grey": "#808080",
        "honeydew": "#f0fff0", "hotpink": "#ff69b4", "indianred": "#cd5c5c", "indigo": "#4b0082",
        "ivory": "#fffff0", "khaki": "#f0e68c", "lavender": "#e6e6fa", "lavenderblush": "#fff0f5",
        "lawngreen": "#7cfc00", "lemonchiffon": "#fffacd", "lightblue": "#add8e6", "lightcoral": "#f08080",
        "lightcyan": "#e0ffff", "lightgoldenrodyellow": "#fafad2", "lightgray": "#d3d3d3", "lightgreen": "#90ee90",
        "lightgrey": "#d3d3d3", "lightpink": "#ffb6c1", "lightsalmon": "#ffa07a", "lightseagreen": "#20b2aa",
        "lightskyblue": "#87cefa", "lightslategray": "#778899", "lightslategrey": "#778899",
        "lightsteelblue": "#b0c4de", "lightyellow": "#ffffe0", "lime": "#00ff00", "limegreen": "#32cd32",
        "linen": "#faf0e6", "magenta": "#ff00ff", "maroon": "#800000", "mediumaquamarine": "#66cdaa",
        "mediumblue": "#0000cd", "mediumorchid": "#ba55d3", "mediumpurple": "#9370db", "mediumseagreen": "#3cb371",
        "mediumslateblue": "#7b68ee", "mediumspringgreen": "#00fa9a", "mediumturquoise": "#48d1cc",
        "mediumvioletred": "#c71585", "midnightblue": "#191970", "mintcream": "#f5fffa", "mistyrose": "#ffe4e1",
        "moccasin": "#ffe4b5", "navajowhite": "#ffdead", "navy": "#000080", "oldlace": "#fdf5e6",
        "olive": "#808000", "olivedrab": "#6b8e23", "orange": "#ffa500", "orangered": "#ff4500",
        "orchid": "#da70d6", "palegoldenrod": "#eee8aa", "palegreen": "#98fb98", "paleturquoise": "#afeeee",
        "palevioletred": "#db7093", "papayawhip": "#ffefd5", "peachpuff": "#ffdab9", "peru": "#cd853f",
        "pink": "#ffc0cb", "plum": "#dda0dd", "powderblue": "#b0e0e6", "purple": "#800080",
        "rebeccapurple": "#663399", "red": "#ff0000", "rosybrown": "#bc8f8f", "royalblue": "#4169e1",
        "saddlebrown": "#8b4513", "salmon": "#fa8072", "sandybrown": "#f4a460", "seagreen": "#2e8b57",
        "seashell": "#fff5ee", "sienna": "#a0522d", "silver": "#c0c0c0", "skyblue": "#87ceeb",
        "slateblue": "#6a5acd", "slategray": "#708090", "slategrey": "#708090", "snow": "#fffafa",
        "springgreen": "#00ff7f", "steelblue": "#4682b4", "tan": "#d2b48c", "teal": "#008080", "thistle": "#d8bfd8",
        "tomato": "#ff6347", "turquoise": "#40e0d0", "violet": "#ee82ee", "wheat": "#f5deb3", "white": "#ffffff",
        "whitesmoke": "#f5f5f5", "yellow": "#ffff00", "yellowgreen": "#9acd32",
    ]
}
