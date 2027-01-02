#if os(tvOS)
import SwiftUI

/// Draws a flow diagram: what came in on the left, what it was used for on the right.
struct TVSankeyView: View {
    @Environment(\.dashboardTheme) private var theme

    let content: TVSankeyContent
    var fontSize: CGFloat = 25

    var body: some View {
        GeometryReader { geometry in
            let layout = TVSankeyLayout(content.sankey, in: geometry.size)
            ZStack(alignment: .topLeading) {
                Canvas { canvas, _ in
                    for ribbon in layout.ribbons {
                        canvas.fill(Self.path(ribbon), with: .linearGradient(
                            Gradient(colors: [theme.color(ribbon.source.tint), theme.color(ribbon.target.tint)]),
                            startPoint: ribbon.start,
                            endPoint: CGPoint(x: ribbon.end.x, y: ribbon.start.y)
                        ))
                    }
                }
                .opacity(theme.isDark ? 0.4 : 0.35)
                ForEach(layout.nodes, id: \.node.id) { placed in
                    RoundedRectangle(cornerRadius: min(5, placed.frame.height / 2), style: .continuous)
                        .fill(theme.color(placed.node.tint))
                        .frame(width: placed.frame.width, height: placed.frame.height)
                        .offset(x: placed.frame.minX, y: placed.frame.minY)
                    label(placed)
                        .frame(width: placed.label.width, height: placed.label.height, alignment: .leading)
                        .offset(x: placed.label.minX, y: placed.label.minY)
                }
            }
        }
    }

    /// The name, and the figure under it where there is room, or after it.
    @ViewBuilder private func label(_ placed: TVSankeyLayout.Placed) -> some View {
        let name = Text(content.name(placed.node))
            .font(.system(size: fontSize, weight: .medium))
            .foregroundStyle(theme.color(.primaryText))
        let value = Text(content.value(placed.node.value))
            .font(.system(size: fontSize - 2).monospacedDigit())
            .foregroundStyle(theme.color(.primaryText).opacity(0.75))
        Group {
            if placed.label.height >= fontSize * 2.3 {
                VStack(alignment: .leading, spacing: 0) {
                    name
                    value
                }
            } else {
                HStack(spacing: 12) {
                    name
                    value
                        .layoutPriority(1)
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private static func path(_ ribbon: TVSankeyLayout.Ribbon) -> Path {
        let (start, end, height) = (ribbon.start, ribbon.end, ribbon.thickness)
        let middle = (start.x + end.x) / 2
        return Path { path in
            path.move(to: start)
            path.addCurve(
                to: end,
                control1: CGPoint(x: middle, y: start.y),
                control2: CGPoint(x: middle, y: end.y)
            )
            path.addLine(to: CGPoint(x: end.x, y: end.y + height))
            path.addCurve(
                to: CGPoint(x: start.x, y: start.y + height),
                control1: CGPoint(x: middle, y: end.y + height),
                control2: CGPoint(x: middle, y: start.y + height)
            )
            path.closeSubpath()
        }
    }
}
#endif
