import SwiftUI

extension Path {
    /// A path from the `d` attribute of an SVG `<path>`: moves, lines and curves, absolute or
    /// relative. For the illustrations ported from the frontend, which are written that way.
    ///
    /// Arcs (`A`) are not read: none of those illustrations has one. A command this does not
    /// know ends the path where it stands.
    init(svgPath data: String) {
        var path = Path()
        var scanner = SVGPathScanner(data)
        var current = CGPoint.zero
        var start = CGPoint.zero
        var lastControl: CGPoint?
        var command: Character = "M"

        while !scanner.isAtEnd {
            if let next = scanner.command() {
                command = next
            }
            let isRelative = command.isLowercase
            let origin = isRelative ? current : .zero
            var control: CGPoint?
            switch command.uppercased() {
            case "M":
                guard let point = scanner.point(from: origin) else { self = path; return }
                path.move(to: point)
                current = point
                start = point
                // Coordinates after the first pair of a move are lines.
                command = isRelative ? "l" : "L"
            case "L":
                guard let point = scanner.point(from: origin) else { self = path; return }
                path.addLine(to: point)
                current = point
            case "H":
                guard let x = scanner.number() else { self = path; return }
                current = CGPoint(x: (isRelative ? current.x : 0) + x, y: current.y)
                path.addLine(to: current)
            case "V":
                guard let y = scanner.number() else { self = path; return }
                current = CGPoint(x: current.x, y: (isRelative ? current.y : 0) + y)
                path.addLine(to: current)
            case "C":
                guard let first = scanner.point(from: origin), let second = scanner.point(from: origin),
                      let end = scanner.point(from: origin) else { self = path; return }
                path.addCurve(to: end, control1: first, control2: second)
                control = second
                current = end
            case "S":
                guard let second = scanner.point(from: origin), let end = scanner.point(from: origin) else {
                    self = path
                    return
                }
                // The first control point mirrors the last curve's second one.
                let first = lastControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                path.addCurve(to: end, control1: first, control2: second)
                control = second
                current = end
            case "Q":
                guard let first = scanner.point(from: origin), let end = scanner.point(from: origin) else {
                    self = path
                    return
                }
                path.addQuadCurve(to: end, control: first)
                current = end
            case "Z":
                path.closeSubpath()
                current = start
                // Nothing but a new command can follow.
                command = "?"
            default:
                self = path
                return
            }
            lastControl = control
        }
        self = path
    }
}
