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

/// Converts an SVG elliptical arc (endpoint parameterization) into cubic Béziers, following the
/// SVG implementation notes (F.6.5 / F.6.6).
enum SVGArc {
    static func add(
        to path: CGMutablePath,
        from start: CGPoint,
        to end: CGPoint,
        radii: CGSize,
        rotationDegrees: CGFloat,
        largeArc: Bool,
        sweep: Bool
    ) {
        var rx = abs(radii.width)
        var ry = abs(radii.height)
        guard start != end else { return }
        guard rx > 0, ry > 0 else {
            path.addLine(to: end)
            return
        }
        let phi = rotationDegrees * .pi / 180
        let cosPhi = cos(phi)
        let sinPhi = sin(phi)

        // Step 1: the start point in the ellipse's rotated frame, relative to the chord midpoint.
        let dx = (start.x - end.x) / 2
        let dy = (start.y - end.y) / 2
        let x1p = cosPhi * dx + sinPhi * dy
        let y1p = -sinPhi * dx + cosPhi * dy

        // Radii too small to span the chord are scaled up uniformly.
        let lambda = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
        if lambda > 1 {
            rx *= sqrt(lambda)
            ry *= sqrt(lambda)
        }

        // Step 2: the center in the rotated frame.
        let numerator = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p
        let denominator = rx * rx * y1p * y1p + ry * ry * x1p * x1p
        var coefficient = sqrt(max(0, numerator / denominator))
        if largeArc == sweep {
            coefficient = -coefficient
        }
        let cxp = coefficient * rx * y1p / ry
        let cyp = -coefficient * ry * x1p / rx

        // Step 3: the center in user space.
        let center = CGPoint(
            x: cosPhi * cxp - sinPhi * cyp + (start.x + end.x) / 2,
            y: sinPhi * cxp + cosPhi * cyp + (start.y + end.y) / 2
        )

        // Step 4: start angle and sweep.
        func angle(_ ux: CGFloat, _ uy: CGFloat, _ vx: CGFloat, _ vy: CGFloat) -> CGFloat {
            let sign: CGFloat = (ux * vy - uy * vx) < 0 ? -1 : 1
            let dot = ux * vx + uy * vy
            let length = sqrt(ux * ux + uy * uy) * sqrt(vx * vx + vy * vy)
            return sign * acos(min(1, max(-1, dot / length)))
        }
        let theta1 = angle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
        var deltaTheta = angle((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry)
        if !sweep, deltaTheta > 0 {
            deltaTheta -= 2 * .pi
        } else if sweep, deltaTheta < 0 {
            deltaTheta += 2 * .pi
        }

        // Each segment spans at most 90°, which keeps the Bézier approximation within ~0.03%.
        let segments = max(1, Int(ceil(abs(deltaTheta) / (.pi / 2) - 0.001)))
        let segmentAngle = deltaTheta / CGFloat(segments)
        let handle = 4.0 / 3.0 * tan(segmentAngle / 4)

        func pointOnEllipse(_ theta: CGFloat) -> CGPoint {
            CGPoint(
                x: center.x + rx * cos(theta) * cosPhi - ry * sin(theta) * sinPhi,
                y: center.y + rx * cos(theta) * sinPhi + ry * sin(theta) * cosPhi
            )
        }
        func derivative(_ theta: CGFloat) -> CGPoint {
            CGPoint(
                x: -rx * sin(theta) * cosPhi - ry * cos(theta) * sinPhi,
                y: -rx * sin(theta) * sinPhi + ry * cos(theta) * cosPhi
            )
        }

        var theta = theta1
        for index in 0 ..< segments {
            let nextTheta = theta + segmentAngle
            let from = pointOnEllipse(theta)
            let to = index == segments - 1 ? end : pointOnEllipse(nextTheta)
            let fromDerivative = derivative(theta)
            let toDerivative = derivative(nextTheta)
            path.addCurve(
                to: to,
                control1: CGPoint(x: from.x + handle * fromDerivative.x, y: from.y + handle * fromDerivative.y),
                control2: CGPoint(x: to.x - handle * toDerivative.x, y: to.y - handle * toDerivative.y)
            )
            theta = nextTheta
        }
    }
}

/// Tokenizer shared by path data, transform lists, dash arrays and other number lists.
struct SVGNumberScanner {
    private let scalars: [Unicode.Scalar]
    private var index = 0

    init(_ string: String) {
        self.scalars = Array(string.unicodeScalars)
    }

    var isAtEnd: Bool { index >= scalars.count }

    mutating func skipSeparators() {
        while index < scalars.count, scalars[index] == "," || CharacterSet.whitespacesAndNewlines
            .contains(scalars[index]) {
            index += 1
        }
    }

    func peekCommand() -> Character? {
        guard index < scalars.count else { return nil }
        let scalar = scalars[index]
        return "MmLlHhVvCcSsQqTtAaZz".unicodeScalars.contains(scalar) ? Character(scalar) : nil
    }

    mutating func scanCommand() -> Character? {
        guard let command = peekCommand() else { return nil }
        index += 1
        return command
    }

    /// Arc flags are a single `0` or `1` and may be written without separators (`a1 1 0 01 5 5`).
    mutating func scanFlag() throws -> Bool {
        skipSeparators()
        guard index < scalars.count, scalars[index] == "0" || scalars[index] == "1" else {
            throw SVGParser.Error.invalid("expected an arc flag")
        }
        defer { index += 1 }
        return scalars[index] == "1"
    }

    mutating func scanNumber() throws -> CGFloat {
        skipSeparators()
        let start = index
        if index < scalars.count, scalars[index] == "-" || scalars[index] == "+" {
            index += 1
        }
        var sawDigit = false
        var sawDot = false
        while index < scalars.count {
            let scalar = scalars[index]
            if CharacterSet.decimalDigits.contains(scalar) {
                sawDigit = true
            } else if scalar == ".", !sawDot {
                sawDot = true
            } else {
                break
            }
            index += 1
        }
        if sawDigit, index < scalars.count, scalars[index] == "e" || scalars[index] == "E" {
            var lookahead = index + 1
            if lookahead < scalars.count, scalars[lookahead] == "-" || scalars[lookahead] == "+" {
                lookahead += 1
            }
            if lookahead < scalars.count, CharacterSet.decimalDigits.contains(scalars[lookahead]) {
                index = lookahead
                while index < scalars.count, CharacterSet.decimalDigits.contains(scalars[index]) {
                    index += 1
                }
            }
        }
        let token = String(String.UnicodeScalarView(scalars[start ..< index]))
        guard sawDigit, let value = Double(token) else {
            index = start
            throw SVGParser.Error.invalid("expected a number at \(start)")
        }
        return CGFloat(value)
    }

    /// Reads every remaining number (for dash arrays, `viewBox`, transform arguments).
    mutating func scanNumbers() throws -> [CGFloat] {
        var numbers: [CGFloat] = []
        skipSeparators()
        while !isAtEnd {
            try numbers.append(scanNumber())
            skipSeparators()
        }
        return numbers
    }
}
