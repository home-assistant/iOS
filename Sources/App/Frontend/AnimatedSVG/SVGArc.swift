import CoreGraphics
import Foundation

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
