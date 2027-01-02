import CoreGraphics
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Draws an SVG that stands still into a picture, for where a picture is all that can be shown: a
/// QR code a notification's text points at, say. `UIImage` reads no SVG itself.
///
/// It draws what `SVGParser` reads, so a file outside that subset gives no picture, never a wrong
/// one. So does one with a mask, a clip path or an animation, which a still picture drawn straight
/// with Core Graphics would leave out, and one that asks for its view box to be stretched or cut.
enum SVGImageRenderer {
    /// A larger file is not read: this is for small pictures in a text, drawn while it is on screen.
    static let maximumDataSize = 2 * 1024 * 1024
    /// The picture is not drawn larger than this on a side, in pixels.
    static let maximumPixelSide: CGFloat = 4096

    /// The picture an SVG file draws, at the size it asks for. `nil` when it is no SVG, or one that
    /// cannot be drawn exactly.
    static func image(from data: Data, scale: CGFloat = 3) -> UIImage? {
        guard data.count <= maximumDataSize, let document = try? SVGParser.parse(data: data),
              document.masks.isEmpty, document.fitsItsViewBoxWhole, isStill(document.root) else {
            return nil
        }
        let size = document.size
        let viewBox = document.viewBox
        guard size.width >= 1, size.height >= 1, viewBox.width > 0, viewBox.height > 0 else {
            return nil
        }
        let format = UIGraphicsImageRendererFormat()
        // Below one pixel a point for a picture that asks for more than the limit on a side.
        format.scale = min(scale, maximumPixelSide / max(size.width, size.height))
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let context = renderer.cgContext
            // The view box is fitted into the picture and centred: `preserveAspectRatio="xMidYMid meet"`.
            let fit = min(size.width / viewBox.width, size.height / viewBox.height)
            context.translateBy(
                x: (size.width - viewBox.width * fit) / 2,
                y: (size.height - viewBox.height * fit) / 2
            )
            context.scaleBy(x: fit, y: fit)
            context.translateBy(x: -viewBox.minX, y: -viewBox.minY)
            context.clip(to: viewBox)
            draw(document.root, in: context)
        }
    }

    /// Whether nothing under a node moves or is cut out by another element.
    private static func isStill(_ node: SVGNode) -> Bool {
        guard node.animation == nil, node.maskID == nil, node.clipPathID == nil else {
            return false
        }
        if case let .group(children) = node.content {
            return children.allSatisfy(isStill)
        }
        return true
    }

    private static func draw(_ node: SVGNode, in context: CGContext) {
        context.saveGState()
        defer { context.restoreGState() }
        context.concatenate(node.transform)
        // An element's opacity is of all it draws together, not of each shape under it.
        let isTranslucent = node.opacity < 1
        if isTranslucent {
            context.setAlpha(node.opacity)
            context.beginTransparencyLayer(auxiliaryInfo: nil)
        }
        switch node.content {
        case let .group(children):
            for child in children {
                draw(child, in: context)
            }
        case let .shape(path, paint):
            draw(path, paint: paint, in: context)
        }
        if isTranslucent {
            context.endTransparencyLayer()
        }
    }

    private static func draw(_ path: CGPath, paint: SVGPaint, in context: CGContext) {
        if let fill = paint.resolvedFill {
            context.addPath(path)
            context.setFillColor(fill)
            context.fillPath(using: paint.fillRuleEvenOdd ? .evenOdd : .winding)
        }
        if let stroke = paint.resolvedStroke, paint.strokeWidth > 0 {
            context.addPath(path)
            context.setStrokeColor(stroke)
            context.setLineWidth(paint.strokeWidth)
            let lineCap: CGLineCap = switch paint.lineCap {
            case .butt: .butt
            case .round: .round
            case .square: .square
            }
            let lineJoin: CGLineJoin = switch paint.lineJoin {
            case .miter: .miter
            case .round: .round
            case .bevel: .bevel
            }
            context.setLineCap(lineCap)
            context.setLineJoin(lineJoin)
            context.setMiterLimit(paint.miterLimit)
            if !paint.dashArray.isEmpty {
                context.setLineDash(phase: paint.dashOffset, lengths: paint.dashArray)
            }
            context.strokePath()
        }
    }
}
