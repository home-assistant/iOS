import CoreGraphics
import Foundation

/// Parsers for the attribute and CSS value types the SVG subset uses: colors, lengths, transforms
/// and easing functions.
enum SVGValueParser {
    // MARK: - Numbers and lengths

    /// A plain number or a `px` length. Percentages and other units are not supported because they
    /// depend on a viewport the subset does not model.
    static func length(_ value: String) throws -> CGFloat {
        var trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed.hasSuffix("px") {
            trimmed.removeLast(2)
        }
        guard let number = Double(trimmed) else {
            throw SVGParser.Error.unsupported("length \"\(value)\"")
        }
        return CGFloat(number)
    }

    static func number(_ value: String) throws -> CGFloat {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed.hasSuffix("%"), let percent = Double(trimmed.dropLast()) {
            return CGFloat(percent / 100)
        }
        guard let number = Double(trimmed) else {
            throw SVGParser.Error.invalid("number \"\(value)\"")
        }
        return CGFloat(number)
    }

    // MARK: - Colors

    /// A solid color, or `nil` for `none`. Gradients, patterns and `currentColor` are not supported.
    static func paint(_ value: String) throws -> CGColor? {
        let trimmed = value.trimmingCharacters(in: .whitespaces).lowercased()
        switch trimmed {
        case "none":
            return nil
        case "currentcolor":
            throw SVGParser.Error.unsupported("currentColor paint")
        default:
            if trimmed.hasPrefix("url(") {
                throw SVGParser.Error.unsupported("gradient or pattern paint \(value)")
            }
            return try color(trimmed)
        }
    }

    static func color(_ value: String) throws -> CGColor {
        let trimmed = value.trimmingCharacters(in: .whitespaces).lowercased()
        if trimmed.hasPrefix("#") {
            return try hexColor(String(trimmed.dropFirst()), original: value)
        }
        if trimmed.hasPrefix("rgb") {
            return try functionalColor(trimmed, original: value)
        }
        if let named = namedColors[trimmed] {
            return try hexColor(named, original: value)
        }
        throw SVGParser.Error.unsupported("color \"\(value)\"")
    }

    private static func hexColor(_ hex: String, original: String) throws -> CGColor {
        let digits: String
        switch hex.count {
        case 3, 4:
            digits = hex.map { "\($0)\($0)" }.joined()
        case 6, 8:
            digits = hex
        default:
            throw SVGParser.Error.invalid("color \"\(original)\"")
        }
        guard var rgba = UInt64(digits, radix: 16) else {
            throw SVGParser.Error.invalid("color \"\(original)\"")
        }
        if digits.count == 6 {
            rgba = rgba << 8 | 0xFF
        }
        return CGColor(
            srgbRed: CGFloat((rgba >> 24) & 0xFF) / 255,
            green: CGFloat((rgba >> 16) & 0xFF) / 255,
            blue: CGFloat((rgba >> 8) & 0xFF) / 255,
            alpha: CGFloat(rgba & 0xFF) / 255
        )
    }

    private static func functionalColor(_ value: String, original: String) throws -> CGColor {
        guard let open = value.firstIndex(of: "("), value.hasSuffix(")") else {
            throw SVGParser.Error.invalid("color \"\(original)\"")
        }
        let components = value[value.index(after: open) ..< value.index(before: value.endIndex)]
            .split(whereSeparator: { $0 == "," || $0 == " " || $0 == "/" })
            .map(String.init)
        guard components.count == 3 || components.count == 4 else {
            throw SVGParser.Error.invalid("color \"\(original)\"")
        }
        func channel(_ component: String) throws -> CGFloat {
            if component.hasSuffix("%") {
                return try number(component)
            }
            return try number(component) / 255
        }
        let alpha = components.count == 4 ? try number(components[3]) : 1
        return try CGColor(
            srgbRed: channel(components[0]),
            green: channel(components[1]),
            blue: channel(components[2]),
            alpha: alpha
        )
    }

    private static let namedColors: [String: String] = [
        "transparent": "00000000", "black": "000000", "white": "ffffff", "red": "ff0000",
        "green": "008000", "blue": "0000ff", "yellow": "ffff00", "cyan": "00ffff", "aqua": "00ffff",
        "magenta": "ff00ff", "fuchsia": "ff00ff", "gray": "808080", "grey": "808080",
        "silver": "c0c0c0", "maroon": "800000", "olive": "808000", "lime": "00ff00",
        "teal": "008080", "navy": "000080", "purple": "800080", "orange": "ffa500",
    ]

    /// Relative luminance with sRGB coefficients, which is what WebKit uses for `<mask>` content
    /// unless the mask asks for `color-interpolation: linearRGB`.
    static func luminance(of color: CGColor) -> CGFloat {
        let srgb = color.converted(
            to: CGColorSpace(name: CGColorSpace.sRGB)!,
            intent: .defaultIntent,
            options: nil
        ) ?? color
        let components = srgb.components ?? [0, 0, 0, 1]
        guard components.count >= 3 else { return components.first ?? 0 }
        return 0.2125 * components[0] + 0.7154 * components[1] + 0.0721 * components[2]
    }

    // MARK: - Transforms

    /// An SVG `transform` attribute: a list of `matrix`, `translate`, `scale`, `rotate`, `skewX` and
    /// `skewY`, with unitless arguments. Also returns the list as `SVGTransformFunction`s when it
    /// only uses functions an animation can interpolate, so an animated element's resting value can
    /// be expressed in the same terms as its keyframes.
    static func transformAttribute(_ value: String) throws
        -> (transform: CGAffineTransform, functions: [SVGTransformFunction]?) {
        var transform = CGAffineTransform.identity
        var functions: [SVGTransformFunction]? = []
        for (name, arguments) in try transformFunctions(value) {
            var scanner = SVGNumberScanner(arguments)
            let numbers = try scanner.scanNumbers()
            let function: CGAffineTransform
            switch (name, numbers.count) {
            case ("matrix", 6):
                function = CGAffineTransform(
                    a: numbers[0], b: numbers[1], c: numbers[2], d: numbers[3], tx: numbers[4], ty: numbers[5]
                )
                functions = nil
            case ("translate", 1), ("translate", 2):
                let translate = SVGTransformFunction.translate(numbers[0], numbers.count == 2 ? numbers[1] : 0)
                function = translate.affineTransform
                functions?.append(translate)
            case ("scale", 1), ("scale", 2):
                let scale = SVGTransformFunction.scale(numbers[0], numbers.count == 2 ? numbers[1] : numbers[0])
                function = scale.affineTransform
                functions?.append(scale)
            case ("rotate", 1):
                let rotate = SVGTransformFunction.rotate(numbers[0])
                function = rotate.affineTransform
                functions?.append(rotate)
            case ("rotate", 3):
                function = CGAffineTransform(translationX: numbers[1], y: numbers[2])
                    .rotated(by: numbers[0] * .pi / 180)
                    .translatedBy(x: -numbers[1], y: -numbers[2])
                functions = nil
            case ("skewX", 1):
                function = CGAffineTransform(a: 1, b: 0, c: tan(numbers[0] * .pi / 180), d: 1, tx: 0, ty: 0)
                functions = nil
            case ("skewY", 1):
                function = CGAffineTransform(a: 1, b: tan(numbers[0] * .pi / 180), c: 0, d: 1, tx: 0, ty: 0)
                functions = nil
            default:
                throw SVGParser.Error.unsupported("transform \(name)(\(arguments))")
            }
            // Functions apply right to left: the last one is closest to the element's content.
            transform = function.concatenating(transform)
        }
        return (transform, functions)
    }

    /// A CSS `transform` value as written in `@keyframes`: `translate`, `translateX/Y`, `scale`,
    /// `scaleX/Y` and `rotate`, with `px` lengths and `deg` / `rad` / `turn` / `grad` angles.
    static func cssTransform(_ value: String) throws -> [SVGTransformFunction] {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed == "none" {
            return []
        }
        return try transformFunctions(trimmed).map { name, arguments in
            let values = arguments.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            switch (name, values.count) {
            case ("translate", 1), ("translate", 2):
                return try .translate(length(values[0]), values.count == 2 ? length(values[1]) : 0)
            case ("translateX", 1):
                return try .translate(length(values[0]), 0)
            case ("translateY", 1):
                return try .translate(0, length(values[0]))
            case ("scale", 1), ("scale", 2):
                let x = try number(values[0])
                return try .scale(x, values.count == 2 ? number(values[1]) : x)
            case ("scaleX", 1):
                return try .scale(number(values[0]), 1)
            case ("scaleY", 1):
                return try .scale(1, number(values[0]))
            case ("rotate", 1):
                return try .rotate(angle(values[0]))
            default:
                throw SVGParser.Error.unsupported("animated transform \(name)(\(arguments))")
            }
        }
    }

    static func affineTransform(_ functions: [SVGTransformFunction]) -> CGAffineTransform {
        functions.reduce(CGAffineTransform.identity) { result, function in
            function.affineTransform.concatenating(result)
        }
    }

    private static func angle(_ value: String) throws -> CGFloat {
        let units: [(String, CGFloat)] = [("deg", 1), ("grad", 0.9), ("rad", 180 / .pi), ("turn", 360)]
        for (unit, factor) in units where value.hasSuffix(unit) {
            return try number(String(value.dropLast(unit.count))) * factor
        }
        if value == "0" {
            return 0
        }
        throw SVGParser.Error.invalid("angle \"\(value)\"")
    }

    /// Splits `name(args) name(args)` into its functions.
    private static func transformFunctions(_ value: String) throws -> [(name: String, arguments: String)] {
        var result: [(String, String)] = []
        var remaining = Substring(value)
        while true {
            remaining = remaining.drop(while: { $0.isWhitespace || $0 == "," })
            guard !remaining.isEmpty else { break }
            guard let open = remaining.firstIndex(of: "("), let close = remaining.firstIndex(of: ")") else {
                throw SVGParser.Error.invalid("transform \"\(value)\"")
            }
            let name = remaining[..<open].trimmingCharacters(in: .whitespaces)
            let arguments = String(remaining[remaining.index(after: open) ..< close])
            result.append((name, arguments))
            remaining = remaining[remaining.index(after: close)...]
        }
        return result
    }

    // MARK: - Easing

    static func timingFunction(_ value: String) throws -> SVGTimingFunction {
        let trimmed = value.trimmingCharacters(in: .whitespaces).lowercased()
        switch trimmed {
        case "linear": return .linear
        case "ease": return .ease
        case "ease-in": return .easeIn
        case "ease-out": return .easeOut
        case "ease-in-out": return .easeInOut
        default:
            guard trimmed.hasPrefix("cubic-bezier("), trimmed.hasSuffix(")") else {
                throw SVGParser.Error.unsupported("timing function \"\(value)\"")
            }
            var scanner = SVGNumberScanner(String(trimmed.dropFirst("cubic-bezier(".count).dropLast()))
            let points = try scanner.scanNumbers()
            guard points.count == 4 else {
                throw SVGParser.Error.invalid("timing function \"\(value)\"")
            }
            return SVGTimingFunction(
                x1: Double(points[0]), y1: Double(points[1]), x2: Double(points[2]), y2: Double(points[3])
            )
        }
    }

    /// `1300ms` or `1.3s`.
    static func time(_ value: String) throws -> TimeInterval {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        if trimmed.hasSuffix("ms"), let milliseconds = Double(trimmed.dropLast(2)) {
            return milliseconds / 1000
        }
        if trimmed.hasSuffix("s"), let seconds = Double(trimmed.dropLast()) {
            return seconds
        }
        throw SVGParser.Error.invalid("time \"\(value)\"")
    }
}
