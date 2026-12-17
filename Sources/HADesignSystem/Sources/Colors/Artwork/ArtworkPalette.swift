import CoreGraphics
import SwiftUI

/// The two colours a media player's card takes from what is playing: the picture's dominant
/// colour behind, and one of its other colours that reads on it in front.
///
/// A port of the frontend's `extractColors` (`common/image/extract_color.ts`), which runs
/// `node-vibrant` over the picture and picks from what it finds.
public struct ArtworkPalette: Equatable, Sendable {
    public let background: Color
    public let foreground: Color

    /// The contrast a foreground has to have with the background, WCAG's level AA.
    private static let contrastRatio = 4.5
    /// How far apart two colours can be, summed over their channels, and still count as similar.
    private static let similarityThreshold = 150
    /// The background brightness under which the fallback foreground is white.
    private static let lightTextBelow = 200.0
    /// The picture is read at a fifth of its size, `node-vibrant`'s default quality.
    private static let quality = 5

    public init(background: Color, foreground: Color) {
        self.background = background
        self.foreground = foreground
    }

    /// The palette of a picture.
    ///
    /// - Parameter colorCount: how many colours the picture is reduced to before choosing. The
    ///   frontend uses 16.
    /// - Returns: `nil` for a picture that could not be read.
    public init?(image: CGImage, colorCount: Int = 16) {
        guard let pixels = Self.pixels(of: image) else {
            return nil
        }
        self.init(pixels: pixels, colorCount: colorCount)
    }

    /// The palette of a picture given as RGBA bytes.
    init?(pixels: [UInt8], colorCount: Int = 16) {
        let swatches = ArtworkColorQuantizer.swatches(pixels: pixels, colorCount: colorCount)
        guard let palette = Self.choose(from: swatches) else {
            return nil
        }
        self.init(
            background: Self.color(palette.background),
            foreground: Self.color(palette.foreground)
        )
    }

    /// The frontend's generator: the most common colour is the background, and the foreground is
    /// the next most common one that contrasts with it, or a similar colour that does.
    static func choose(from swatches: [ArtworkSwatch]) -> (background: ArtworkSwatch, foreground: ArtworkSwatch)? {
        // Most populated first; equal populations keep the quantizer's order.
        let colors = swatches.enumerated()
            .sorted { ($1.element.population, $0.offset) < ($0.element.population, $1.offset) }
            .map(\.element)
        guard let background = colors.first else {
            return nil
        }
        func contrasts(_ color: ArtworkSwatch) -> Bool {
            background.contrastRatio(with: color) > contrastRatio
        }
        for index in colors.indices.dropFirst() {
            let color = colors[index]
            if contrasts(color) {
                return (background, color)
            }
            // The right colour with the wrong contrast: a similar one further down may do.
            let similar = colors[(index + 1)...].first { other in
                let difference = abs(color.red - other.red) + abs(color.green - other.green)
                    + abs(color.blue - other.blue)
                return difference <= similarityThreshold && contrasts(other)
            }
            if let similar {
                return (background, similar)
            }
        }
        let value = background.yiq < lightTextBelow ? 255 : 0
        return (background, ArtworkSwatch(red: value, green: value, blue: value, population: 0))
    }

    private static func color(_ swatch: ArtworkSwatch) -> Color {
        Color(
            red: Double(swatch.red) / 255,
            green: Double(swatch.green) / 255,
            blue: Double(swatch.blue) / 255
        )
    }

    /// The picture's pixels as RGBA bytes, at a fifth of its size.
    private static func pixels(of image: CGImage) -> [UInt8]? {
        let width = max(image.width / quality, 1)
        let height = max(image.height / quality, 1)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else {
                return false
            }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? pixels : nil
    }
}
