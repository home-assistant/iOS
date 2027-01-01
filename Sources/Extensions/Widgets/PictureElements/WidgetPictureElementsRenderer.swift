import CoreGraphics
import ImageIO
import Shared
import UIKit

/// Draws the background and its layers into one picture.
///
/// iOS ends a widget extension above about 30 MB, and WidgetKit refuses pictures much larger than
/// the widget. So originals are decoded one at a time, subsampled, and the result is capped.
enum WidgetPictureElementsRenderer {
    /// Cap on the drawn picture, about 3 MB. A large widget is drawn slightly less sharp.
    static let maximumPixelCount: CGFloat = 750_000
    /// Cap on what an original is decoded from. A larger one is read at 1/2, 1/4 or 1/8 size.
    static let maximumDecodedPixelCount: CGFloat = 1_000_000

    /// `displayScale`, lowered when the picture would exceed `maximumPixelCount`.
    static func scale(for size: CGSize, displayScale: CGFloat) -> CGFloat {
        let pixelCount = size.width * size.height * displayScale * displayScale
        guard pixelCount > maximumPixelCount else { return displayScale }
        return displayScale * (maximumPixelCount / pixelCount).squareRoot()
    }

    /// `size` is the size before rotation.
    /// `nil` when the background is not a picture.
    static func image(
        background: Data,
        layers: [(layer: WidgetPictureElementsLayer, data: Data)],
        size: CGSize,
        rotation: WidgetPictureElementsRotation,
        scale: CGFloat
    ) -> UIImage? {
        // Decode before allocating the canvas: decoding is the memory peak.
        var decoded = decode(background, maximumPixelSize: max(size.width, size.height) * scale)
        guard decoded != nil else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        // Extended range would double the memory on wide-color screens.
        format.preferredRange = .standard
        let turnedSize = rotation == .none ? size : CGSize(width: size.height, height: size.width)
        return UIGraphicsImageRenderer(size: turnedSize, format: format).image { context in
            if rotation != .none {
                context.cgContext.translateBy(x: turnedSize.width / 2, y: turnedSize.height / 2)
                // Positive is clockwise: the origin is top-left.
                context.cgContext.rotate(by: rotation == .right ? .pi / 2 : -.pi / 2)
                context.cgContext.translateBy(x: -size.width / 2, y: -size.height / 2)
            }
            autoreleasepool {
                if let decoded {
                    UIImage(cgImage: decoded).draw(in: CGRect(origin: .zero, size: size))
                }
                // Free it before decoding the layers.
                decoded = nil
            }
            for (layer, data) in layers {
                autoreleasepool {
                    guard let pixelSize = pixelSize(of: data) else { return }
                    let frame = frame(of: layer, pixelSize: pixelSize, in: size)
                    guard let image = decode(data, maximumPixelSize: max(frame.width, frame.height) * scale) else { return }
                    UIImage(cgImage: image).draw(
                        in: frame,
                        blendMode: blendMode(css: layer.blendMode),
                        alpha: alpha(of: layer)
                    )
                }
            }
        }
    }

    static func frame(of layer: WidgetPictureElementsLayer, pixelSize: CGSize, in size: CGSize) -> CGRect {
        let width = layer.width * size.width
        let height = width * pixelSize.height / max(pixelSize.width, 1)
        return CGRect(
            x: layer.position.x * size.width - layer.anchor.x * width,
            y: layer.position.y * size.height - layer.anchor.y * height,
            width: width,
            height: height
        )
    }

    static func alpha(of layer: WidgetPictureElementsLayer) -> CGFloat {
        min(max(layer.opacity ?? 1, 0), 1)
    }

    static func blendMode(css: String?) -> CGBlendMode {
        switch css {
        case "lighten": return .lighten
        case "screen": return .screen
        case "multiply": return .multiply
        case "darken": return .darken
        case "overlay": return .overlay
        case "color-dodge": return .colorDodge
        case "plus-lighter": return .plusLighter
        default: return .normal
        }
    }

    /// The average color of a thin strip along each edge.
    static func edgeColors(of picture: UIImage) -> WidgetPictureElementsEdgeColors? {
        guard let image = picture.cgImage else { return nil }
        let (width, height) = (image.width, image.height)
        // 2% of each side, at least one pixel.
        let (across, down) = (max(width / 50, 1), max(height / 50, 1))
        guard let top = color(of: image, in: CGRect(x: 0, y: 0, width: width, height: down)),
              let bottom = color(of: image, in: CGRect(x: 0, y: height - down, width: width, height: down)),
              let left = color(of: image, in: CGRect(x: 0, y: 0, width: across, height: height)),
              let right = color(of: image, in: CGRect(x: width - across, y: 0, width: across, height: height)) else { return nil }
        return .init(top: top, bottom: bottom, left: left, right: right)
    }

    /// The average color of a region, keeping its transparency.
    private static func color(of image: CGImage, in frame: CGRect) -> UIColor? {
        guard let strip = image.cropping(to: frame) else { return nil }
        var pixels = [UInt8](repeating: 0, count: strip.width * strip.height * 4)
        guard let context = CGContext(
            data: &pixels, width: strip.width, height: strip.height, bitsPerComponent: 8,
            bytesPerRow: strip.width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.draw(strip, in: CGRect(x: 0, y: 0, width: strip.width, height: strip.height))
        var sums = [0, 0, 0, 0]
        for (index, value) in pixels.enumerated() {
            sums[index % 4] += Int(value)
        }
        // Premultiplied alpha: divide by the alpha sum.
        let solid = CGFloat(max(sums[3], 1))
        return UIColor(
            red: CGFloat(sums[0]) / solid,
            green: CGFloat(sums[1]) / solid,
            blue: CGFloat(sums[2]) / solid,
            alpha: CGFloat(sums[3]) / CGFloat(strip.width * strip.height * 255)
        )
    }

    /// Pixel size as displayed (orientation applied), read without decoding.
    static func pixelSize(of data: Data) -> CGSize? {
        CGImageSourceCreateWithData(data as CFData, nil).flatMap { pixelSize(of: $0) }
    }

    private static func pixelSize(of source: CGImageSource) -> CGSize? {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? CGFloat,
              let height = properties[kCGImagePropertyPixelHeight] as? CGFloat,
              width > 0, height > 0 else { return nil }
        // Orientations 5 to 8 are stored rotated by 90°.
        let isOnItsSide = (properties[kCGImagePropertyOrientation] as? Int ?? 1) >= 5
        return isOnItsSide ? CGSize(width: height, height: width) : CGSize(width: width, height: height)
    }

    /// 1, 2, 4 or 8: how much each side is shrunk while decoding.
    static func subsampleFactor(for pixelSize: CGSize) -> Int {
        var factor = 1
        while pixelSize.width * pixelSize.height / CGFloat(factor * factor) > maximumDecodedPixelCount, factor < 8 {
            factor *= 2
        }
        return factor
    }

    static func decode(_ data: Data, maximumPixelSize: CGFloat) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        var size = max(maximumPixelSize, 1)
        var options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        if let pixelSize = pixelSize(of: source) {
            let factor = subsampleFactor(for: pixelSize)
            if factor > 1 {
                options[kCGImageSourceSubsampleFactor] = factor
                // A larger size would make ImageIO decode the whole original.
                size = min(size, (max(pixelSize.width, pixelSize.height) / CGFloat(factor)).rounded(.down))
            }
        }
        options[kCGImageSourceThumbnailMaxPixelSize] = size
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}
