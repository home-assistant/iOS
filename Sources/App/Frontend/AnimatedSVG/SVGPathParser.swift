import CoreGraphics
import Foundation

/// Parses SVG path data (`d`) into a `CGPath`. Supports the whole path grammar: absolute and relative
/// `M L H V C S Q T A Z`, implicit repeated commands, and compact number forms like `1.5.5` or `1-2`.
enum SVGPathParser {
    static func path(from data: String) throws -> CGPath {
        var scanner = SVGNumberScanner(data)
        let path = CGMutablePath()
        var command: Character?
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        // Reflected control points for the smooth `S` / `T` commands.
        var lastCubicControl: CGPoint?
        var lastQuadControl: CGPoint?

        while true {
            scanner.skipSeparators()
            guard !scanner.isAtEnd else { break }
            if let next = scanner.scanCommand() {
                command = next
            } else if command == nil {
                throw SVGParser.Error.invalid("path data must start with a command: \(data)")
            } else if command == "M" || command == "m" {
                // Coordinates after a moveto are implicit linetos.
                command = command == "M" ? "L" : "l"
            }
            guard let command else { break }
            let relative = command.isLowercase
            let origin = relative ? current : .zero

            func point() throws -> CGPoint {
                let x = try scanner.scanNumber()
                let y = try scanner.scanNumber()
                return CGPoint(x: origin.x + x, y: origin.y + y)
            }

            var cubicControl: CGPoint?
            var quadControl: CGPoint?

            switch command.uppercased() {
            case "M":
                current = try point()
                subpathStart = current
                path.move(to: current)
            case "L":
                current = try point()
                path.addLine(to: current)
            case "H":
                current.x = try scanner.scanNumber() + (relative ? current.x : 0)
                path.addLine(to: current)
            case "V":
                current.y = try scanner.scanNumber() + (relative ? current.y : 0)
                path.addLine(to: current)
            case "C":
                let control1 = try point()
                let control2 = try point()
                current = try point()
                path.addCurve(to: current, control1: control1, control2: control2)
                cubicControl = control2
            case "S":
                let control1 = lastCubicControl.map { reflect($0, around: current) } ?? current
                let control2 = try point()
                current = try point()
                path.addCurve(to: current, control1: control1, control2: control2)
                cubicControl = control2
            case "Q":
                let control = try point()
                current = try point()
                path.addQuadCurve(to: current, control: control)
                quadControl = control
            case "T":
                let control = lastQuadControl.map { reflect($0, around: current) } ?? current
                current = try point()
                path.addQuadCurve(to: current, control: control)
                quadControl = control
            case "A":
                let radiusX = try scanner.scanNumber()
                let radiusY = try scanner.scanNumber()
                let rotation = try scanner.scanNumber()
                let largeArc = try scanner.scanFlag()
                let sweep = try scanner.scanFlag()
                let end = try point()
                SVGArc.add(
                    to: path,
                    from: current,
                    to: end,
                    radii: CGSize(width: radiusX, height: radiusY),
                    rotationDegrees: rotation,
                    largeArc: largeArc,
                    sweep: sweep
                )
                current = end
            default:
                // `Z`, the only command left: `scanCommand` returns path commands only.
                path.closeSubpath()
                current = subpathStart
            }
            lastCubicControl = cubicControl
            lastQuadControl = quadControl
            if command == "Z" || command == "z" {
                // `Z` takes no arguments, so whatever follows it must be a new command.
                scanner.skipSeparators()
                if !scanner.isAtEnd, scanner.peekCommand() == nil {
                    throw SVGParser.Error.invalid("number after closepath in \(data)")
                }
            }
        }
        return path
    }

    private static func reflect(_ point: CGPoint, around center: CGPoint) -> CGPoint {
        CGPoint(x: 2 * center.x - point.x, y: 2 * center.y - point.y)
    }
}
