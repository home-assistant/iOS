#if os(tvOS)
import SwiftUI

/// A part of a half circle, from the left over the top to the right.
struct TVGaugeArc: Shape {
    static let width: CGFloat = 26
    static let style = StrokeStyle(lineWidth: width)

    /// From 0 on the left to 1 on the right.
    let from: Double
    let to: Double

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addArc(
                center: CGPoint(x: rect.midX, y: rect.maxY),
                radius: min(rect.width / 2, rect.height) - Self.width / 2,
                startAngle: .degrees(180 + 180 * from),
                endAngle: .degrees(180 + 180 * to),
                clockwise: false
            )
        }
    }
}
#endif
