#if os(tvOS)
import SwiftUI

/// What points at a place on the arc, from outside the text in its middle.
struct TVGaugeNeedle: Shape {
    let share: Double

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.maxY)
        let radius = min(rect.width / 2, rect.height)
        let angle = Double.pi * (1 + share)
        func point(_ distance: CGFloat, _ offset: Double) -> CGPoint {
            CGPoint(x: centre.x + distance * cos(angle + offset), y: centre.y + distance * sin(angle + offset))
        }
        return Path { path in
            path.addLines([
                point(radius + 2, 0),
                point(radius - TVGaugeArc.width - 16, -0.11),
                point(radius - TVGaugeArc.width - 16, 0.11),
            ])
            path.closeSubpath()
        }
    }
}
#endif
