import SwiftUI

/// Every hue around a circle, fading to white in the middle.
struct WatchEntityColorWheel: View {
    var body: some View {
        GeometryReader { proxy in
            Circle()
                .fill(AngularGradient(
                    colors: stride(from: 0.0, through: 1.0, by: 1.0 / 12).map { Color(
                        hue: $0,
                        saturation: 1,
                        brightness: 1
                    ) },
                    center: .center
                ))
                .overlay {
                    Circle().fill(RadialGradient(
                        colors: [.white, .white.opacity(0)],
                        center: .center,
                        startRadius: 0,
                        endRadius: min(proxy.size.width, proxy.size.height) / 2
                    ))
                }
        }
        .accessibilityHidden(true)
    }

    /// The hue and saturation at a point of a wheel of the given size, both 0...1.
    static func color(at point: CGPoint, in size: CGSize) -> (hue: Double, saturation: Double) {
        let radius = min(size.width, size.height) / 2
        let offset = CGPoint(x: point.x - size.width / 2, y: point.y - size.height / 2)
        let angle = atan2(Double(offset.y), Double(offset.x))
        let hue = (angle < 0 ? angle + 2 * .pi : angle) / (2 * .pi)
        let distance = radius > 0 ? Double(hypot(offset.x, offset.y) / radius) : 0
        return (hue, min(max(distance, 0), 1))
    }

    /// Where a hue and saturation are on a wheel of the given size.
    static func point(hue: Double, saturation: Double, in size: CGSize) -> CGPoint {
        let radius = Double(min(size.width, size.height) / 2) * saturation
        return CGPoint(
            x: size.width / 2 + CGFloat(cos(hue * 2 * .pi) * radius),
            y: size.height / 2 + CGFloat(sin(hue * 2 * .pi) * radius)
        )
    }
}

#Preview {
    WatchEntityColorWheel().frame(width: 180, height: 180)
}
