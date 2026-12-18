import Foundation

/// The colour arithmetic the frontend's themes are derived with: CIE Lab (chroma.js, as the
/// frontend's `convert-color` ports it), OKLCH (culori, behind its palettes) and WCAG contrast.
enum ThemeColorMath {
    typealias Lab = (l: Double, a: Double, b: Double)
    typealias Oklch = (l: Double, c: Double, h: Double)

    // MARK: - Lab

    private static let xn = 0.95047
    private static let yn = 1.0
    private static let zn = 1.08883
    private static let t0 = 0.137931034
    private static let t1 = 0.206896552
    private static let t2 = 0.12841855
    private static let t3 = 0.008856452

    private static func rgbToXyz(_ value: Double) -> Double {
        let value = value / 255
        return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    private static func xyzToLab(_ value: Double) -> Double {
        value > t3 ? pow(value, 1.0 / 3) : value / t2 + t0
    }

    private static func xyzToRgb(_ value: Double) -> Double {
        255 * (value <= 0.00304 ? 12.92 * value : 1.055 * pow(value, 1 / 2.4) - 0.055)
    }

    private static func labToXyz(_ value: Double) -> Double {
        value > t1 ? value * value * value : t2 * (value - t0)
    }

    /// `rgb2lab`.
    static func lab(_ color: ThemeColor) -> Lab {
        let red = rgbToXyz(color.red), green = rgbToXyz(color.green), blue = rgbToXyz(color.blue)
        let x = xyzToLab((0.4124564 * red + 0.3575761 * green + 0.1804375 * blue) / xn)
        let y = xyzToLab((0.2126729 * red + 0.7151522 * green + 0.072175 * blue) / yn)
        let z = xyzToLab((0.0193339 * red + 0.119192 * green + 0.9503041 * blue) / zn)
        let lightness = 116 * y - 16
        return (lightness < 0 ? 0 : lightness, 500 * (x - y), 200 * (y - z))
    }

    /// `lab2rgb`, rounded to whole channels as the frontend's is.
    static func color(_ lab: Lab) -> ThemeColor {
        var y = (lab.l + 16) / 116
        var x = lab.a.isNaN ? y : y + lab.a / 500
        var z = lab.b.isNaN ? y : y - lab.b / 200
        y = yn * labToXyz(y)
        x = xn * labToXyz(x)
        z = zn * labToXyz(z)
        func clamp(_ value: Double) -> Double { min(max(value.rounded(), 0), 255) }
        return ThemeColor(
            red: clamp(xyzToRgb(3.2404542 * x - 1.5371385 * y - 0.4985314 * z)),
            green: clamp(xyzToRgb(-0.969266 * x + 1.8760108 * y + 0.041556 * z)),
            blue: clamp(xyzToRgb(0.0556434 * x - 0.2040259 * y + 1.0572252 * z))
        )
    }

    /// `labDarken`: 18 points of lightness for each step.
    static func darken(_ lab: Lab, by amount: Double = 1) -> Lab {
        (lab.l - 18 * amount, lab.a, lab.b)
    }

    static func brighten(_ lab: Lab, by amount: Double = 1) -> Lab {
        darken(lab, by: -amount)
    }

    // MARK: - OKLCH

    private static func linear(_ value: Double) -> Double {
        let value = value / 255
        let magnitude = abs(value)
        let result = magnitude <= 0.04045 ? magnitude / 12.92 : pow((magnitude + 0.055) / 1.055, 2.4)
        return value < 0 ? -result : result
    }

    private static func gamma(_ value: Double) -> Double {
        let magnitude = abs(value)
        let result = magnitude > 0.0031308 ? 1.055 * pow(magnitude, 1 / 2.4) - 0.055 : magnitude * 12.92
        return (value < 0 ? -result : result) * 255
    }

    /// culori's `oklch()` of an sRGB colour.
    static func oklch(_ color: ThemeColor) -> Oklch {
        let red = linear(color.red), green = linear(color.green), blue = linear(color.blue)
        let l = cbrt(0.412221469470763 * red + 0.5363325372617348 * green + 0.0514459932675022 * blue)
        let m = cbrt(0.2119034958178252 * red + 0.6806995506452344 * green + 0.1073969535369406 * blue)
        let s = cbrt(0.0883024591900564 * red + 0.2817188391361215 * green + 0.6299787016738223 * blue)
        let lightness = 0.210454268309314 * l + 0.7936177747023054 * m - 0.0040720430116193 * s
        let a = 1.9779985324311684 * l - 2.42859224204858 * m + 0.450593709617411 * s
        let b = 0.0259040424655478 * l + 0.7827717124575296 * m - 0.8086757549230774 * s
        let chroma = (a * a + b * b).squareRoot()
        var hue = chroma == 0 ? 0 : atan2(b, a) * 180 / .pi
        if hue < 0 {
            hue += 360
        }
        return (lightness, chroma, hue)
    }

    /// culori's `formatHex` of an OKLCH colour: back to sRGB, clamped to it. The constants are
    /// culori's own, so that a shade rounds to the same hex as in the frontend.
    static func color(_ oklch: Oklch) -> ThemeColor {
        let a = oklch.c * cos(oklch.h * .pi / 180)
        let b = oklch.c * sin(oklch.h * .pi / 180)
        let l = pow(oklch.l * 0.99999999845051981432 + 0.39633779217376785678 * a + 0.21580375806075880339 * b, 3)
        let m = pow(oklch.l * 1.0000000088817607767 - 0.1055613423236563494 * a - 0.063854174771705903402 * b, 3)
        let s = pow(oklch.l * 1.0000000546724109177 - 0.089484182094965759684 * a - 1.2914855378640917399 * b, 3)
        func clamp(_ value: Double) -> Double { min(max(value, 0), 255) }
        return ThemeColor(
            red: clamp(gamma(4.076741661347994 * l - 3.307711590408193 * m + 0.230969928729428 * s)),
            green: clamp(gamma(-1.2684380040921763 * l + 2.6097574006633715 * m - 0.3413193963102197 * s)),
            blue: clamp(gamma(-0.004196086541837188 * l - 0.7034186144594493 * m + 1.7076147009309444 * s))
        )
    }

    // MARK: - Contrast

    /// WCAG's relative luminance, as culori computes it.
    static func luminance(_ color: ThemeColor) -> Double {
        0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
    }

    /// WCAG's contrast ratio, `rgbContrast`.
    static func contrast(_ first: ThemeColor, _ second: ThemeColor) -> Double {
        let one = luminance(first), two = luminance(second)
        return (max(one, two) + 0.05) / (min(one, two) + 0.05)
    }

    /// `generateColorPalette`: shades of a colour from 5 (darkest) to 95 (lightest), the colour
    /// itself at 50, by name (`ha-color-<label>-<step>`, so `-5` where the core palette has `-05`).
    static func palette(of base: ThemeColor, label: String) -> [String: String] {
        let steps = [5, 10, 20, 30, 40, 50, 60, 70, 80, 90, 95]
        let lch = oklch(base)
        var palette: [String: String] = [:]
        for step in steps {
            let shade: Oklch
            if step == 50 {
                shade = lch
            } else if step < 50 {
                let factor = Double(step) / 50
                shade = (lch.l * factor, lch.c * (0.9 + 0.1 * factor), lch.h)
            } else {
                let factor = Double(step - 50) / 45
                shade = (min(1, lch.l + (1 - lch.l) * factor), lch.c * max(0, 1 - factor * 0.7), lch.h)
            }
            // Named as the frontend names them, without the core palette's leading zero.
            palette["ha-color-\(label)-\(step)"] = color(shade).hex
        }
        return palette
    }
}
