import SwiftUI

/// A line through a day of values, filled down to the edge of the screen.
struct WatchEntitySparkline: View {
    let series: [Double]
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            let points = Self.points(for: series, in: proxy.size)
            ZStack {
                Self.area(points, height: proxy.size.height)
                    .fill(LinearGradient(
                        colors: [color.opacity(0.75), color.opacity(0.25)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                Self.line(points).stroke(color, style: .init(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }
        }
        .accessibilityHidden(true)
    }

    /// Where each value is drawn: spread over the width, the highest near the top and the lowest
    /// well above the bottom, so the labels under the line have room.
    static func points(for series: [Double], in size: CGSize) -> [CGPoint] {
        guard let low = series.min(), let high = series.max(), series.count > 1 else { return [] }
        let span = high > low ? high - low : 1
        return series.enumerated().map { index, value in
            CGPoint(
                x: size.width * CGFloat(index) / CGFloat(series.count - 1),
                y: 4 + size.height * 0.62 * CGFloat(1 - (value - low) / span)
            )
        }
    }

    static func line(_ points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for index in points.indices.dropFirst() {
            let previous = points[index - 1], point = points[index]
            let middle = (previous.x + point.x) / 2
            path.addCurve(
                to: point,
                control1: CGPoint(x: middle, y: previous.y),
                control2: CGPoint(x: middle, y: point.y)
            )
        }
        return path
    }

    static func area(_ points: [CGPoint], height: CGFloat) -> Path {
        var path = line(points)
        guard let first = points.first, let last = points.last else { return path }
        path.addLine(to: CGPoint(x: last.x, y: height))
        path.addLine(to: CGPoint(x: first.x, y: height))
        path.closeSubpath()
        return path
    }
}

#Preview {
    WatchEntitySparkline(series: [19, 18, 18.5, 20, 22, 21.5], color: .blue)
        .frame(width: 208, height: 120)
        .background(.black)
}
