import SwiftUI

/// The wheel, with its colours reaching the edges of the screen, and a handle on the picked colour.
/// It only draws: the watch moves the handle.
public struct WatchEntityColorWheelView: View {
    let hue: Double
    let saturation: Double

    public init(hue: Double, saturation: Double) {
        self.hue = hue
        self.saturation = saturation
    }

    /// The wheel's size on a screen of the given size.
    public static func wheelSize(in size: CGSize) -> CGSize {
        let side = min(size.width, size.height) * 0.86
        return CGSize(width: side, height: side)
    }

    /// The hue and saturation, 0...1, at a point of a screen of the given size.
    public static func color(at point: CGPoint, in size: CGSize) -> (hue: Double, saturation: Double) {
        let wheel = wheelSize(in: size)
        let origin = CGPoint(x: (size.width - wheel.width) / 2, y: (size.height - wheel.height) / 2)
        return WatchEntityColorWheel.color(at: CGPoint(x: point.x - origin.x, y: point.y - origin.y), in: wheel)
    }

    public var body: some View {
        GeometryReader { proxy in
            let wheel = Self.wheelSize(in: proxy.size)
            ZStack {
                // The same wheel, far larger and blurred, so the colour reaches the edges.
                WatchEntityColorWheel()
                    .frame(width: wheel.width * 2.8, height: wheel.height * 2.8)
                    .blur(radius: 40)
                    .opacity(0.75)
                WatchEntityColorWheel()
                    .frame(width: wheel.width, height: wheel.height)
                    .overlay(alignment: .topLeading) {
                        Circle()
                            .fill(Color(hue: hue, saturation: saturation, brightness: 1))
                            .overlay { Circle().strokeBorder(.white, lineWidth: 2.5) }
                            .frame(width: 36, height: 36)
                            .position(WatchEntityColorWheel.point(hue: hue, saturation: saturation, in: wheel))
                    }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
    }
}

#Preview {
    WatchEntityColorWheelView(hue: 0.02, saturation: 0.7)
        .frame(width: 208, height: 248)
}
