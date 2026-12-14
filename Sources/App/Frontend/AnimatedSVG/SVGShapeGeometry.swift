import CoreGraphics
import Foundation

/// Geometry of the basic shapes, as a path in the element's user space.
enum SVGShapeGeometry {
    static func path(for element: SVGXMLTree.Element) throws -> CGPath {
        /// A missing geometry attribute is 0, as in SVG.
        func value(_ name: String) throws -> CGFloat {
            try element.attributes[name].map(SVGValueParser.length) ?? 0
        }

        switch element.name {
        case "path":
            return try SVGPathParser.path(from: element.attributes["d"] ?? "")
        case "rect":
            let rect = try CGRect(x: value("x"), y: value("y"), width: value("width"), height: value("height"))
            var rx = try element.attributes["rx"].map(SVGValueParser.length)
            var ry = try element.attributes["ry"].map(SVGValueParser.length)
            rx = rx ?? ry
            ry = ry ?? rx
            let cornerWidth = min(rx ?? 0, rect.width / 2)
            let cornerHeight = min(ry ?? 0, rect.height / 2)
            guard cornerWidth > 0, cornerHeight > 0 else { return CGPath(rect: rect, transform: nil) }
            return CGPath(roundedRect: rect, cornerWidth: cornerWidth, cornerHeight: cornerHeight, transform: nil)
        case "circle":
            let radius = try value("r")
            return try CGPath(
                ellipseIn: CGRect(
                    x: value("cx") - radius,
                    y: value("cy") - radius,
                    width: 2 * radius,
                    height: 2 * radius
                ),
                transform: nil
            )
        case "ellipse":
            let rx = try value("rx")
            let ry = try value("ry")
            return try CGPath(
                ellipseIn: CGRect(x: value("cx") - rx, y: value("cy") - ry, width: 2 * rx, height: 2 * ry),
                transform: nil
            )
        case "line":
            let path = CGMutablePath()
            try path.move(to: CGPoint(x: value("x1"), y: value("y1")))
            try path.addLine(to: CGPoint(x: value("x2"), y: value("y2")))
            return path
        default:
            // `polyline` or `polygon`: the parser only asks for the shapes in `shapeElements`.
            var scanner = SVGNumberScanner(element.attributes["points"] ?? "")
            let numbers = try scanner.scanNumbers()
            let points = stride(from: 0, to: numbers.count - 1, by: 2).map {
                CGPoint(x: numbers[$0], y: numbers[$0 + 1])
            }
            let path = CGMutablePath()
            path.addLines(between: points)
            if element.name == "polygon" {
                path.closeSubpath()
            }
            return path
        }
    }
}
