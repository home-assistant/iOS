#if !os(watchOS)
import SwiftUI

/// A small graph of a weather forecast with the days or hours under it: a temperature range per
/// day, a line of hourly temperatures, or how much rain falls per day or hour.
///
/// Frontend counterpart: the SVGs of `hui-temperature-forecast-card-feature` and
/// `hui-precipitation-forecast-card-feature`, with the labels of their `graph-labels.ts`. Where
/// the bars sit is worked out by the caller, as fractions of the graph; how they are drawn is the
/// frontend's, measure for measure.
public struct HAForecastGraph: View {
    /// `LABEL_HEIGHT` and `LABEL_GAP`.
    private static let labelHeight: CGFloat = 10
    private static let labelGap: CGFloat = 2
    /// The room above and below the bars of a daily graph.
    private static let padding: CGFloat = 4
    private static let dotRadius: CGFloat = 1.5
    /// `--feature-precipitation-opacity`.
    private static let amountOpacity = 0.4
    /// `.line` and `.fill` of `hui-graph-base`, and its `strokeWidth`.
    private static let lineOpacity = 0.8
    private static let fillOpacity = 0.1
    private static let lineWidth: CGFloat = 2

    private let chart: HAForecastChart
    private let labels: HAForecastLabels?
    private let color: Color
    private let height: CGFloat

    /// - Parameters:
    ///   - labels: what is written under the graph, `nil` for nothing.
    ///   - color: what the bars or the line are painted in when they have no colours of their own.
    ///   - height: the whole graph's, labels included: a card feature's height.
    public init(chart: HAForecastChart, labels: HAForecastLabels? = nil, color: Color, height: CGFloat = 42) {
        self.chart = chart
        self.labels = labels
        self.color = color
        self.height = height
    }

    public var body: some View {
        VStack(spacing: .zero) {
            if case let .message(text) = chart {
                Text(text)
                    // `--ha-font-size-s`.
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                Canvas { context, size in
                    switch chart {
                    case let .bars(bars, style, slots):
                        let slotWidth = size.width / CGFloat(max(slots, 1))
                        for bar in bars {
                            draw(bar, style: style, slotWidth: slotWidth, in: size, context: &context)
                        }
                    case let .line(points, baseline, colors):
                        let scaled = points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                        guard let first = scaled.first, let last = scaled.last else {
                            return
                        }
                        var line = Path()
                        line.move(to: first)
                        for segment in HASparklineGeometry.segments(for: scaled) {
                            line.addQuadCurve(to: segment.end, control: segment.control)
                        }
                        var area = line
                        area.addLine(to: CGPoint(x: last.x, y: baseline * size.height))
                        area.addLine(to: CGPoint(x: 0, y: baseline * size.height))
                        area.closeSubpath()
                        let paint = Self.shading(colors.isEmpty ? [color] : colors, from: 0, to: size.height)
                        context.drawLayer { layer in
                            layer.opacity = Self.fillOpacity
                            layer.fill(area, with: paint)
                        }
                        context.drawLayer { layer in
                            layer.opacity = Self.lineOpacity
                            layer.stroke(
                                line,
                                with: paint,
                                style: StrokeStyle(lineWidth: Self.lineWidth, lineCap: .round, lineJoin: .round)
                            )
                        }
                    case .message:
                        break
                    }
                }
                .padding(.bottom, labels == nil ? .zero : Self.labelGap)
                if let labels {
                    Group {
                        switch labels {
                        case let .even(texts):
                            HStack(spacing: .zero) {
                                ForEach(Array(texts.enumerated()), id: \.offset) { _, text in
                                    Text(text)
                                        .frame(maxWidth: .infinity)
                                }
                            }
                        case let .justified(texts):
                            HStack(spacing: .zero) {
                                ForEach(Array(texts.enumerated()), id: \.offset) { index, text in
                                    Text(text)
                                    if index < texts.count - 1 {
                                        Spacer(minLength: .zero)
                                    }
                                }
                            }
                        case let .slots(count, texts):
                            GeometryReader { proxy in
                                let slotWidth = proxy.size.width / CGFloat(max(count, 1))
                                ForEach(texts.keys.sorted(), id: \.self) { slot in
                                    Text(texts[slot] ?? "")
                                        .fixedSize()
                                        .position(
                                            x: slotWidth * (CGFloat(slot) + 0.5),
                                            y: Self.labelHeight / 2
                                        )
                                }
                            }
                        }
                    }
                    .font(.system(size: 9))
                    .lineLimit(1)
                    .foregroundStyle(.secondary)
                    .frame(height: Self.labelHeight)
                }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }

    private func draw(
        _ bar: HAForecastBar,
        style: HAForecastBarStyle,
        slotWidth: CGFloat,
        in size: CGSize,
        context: inout GraphicsContext
    ) {
        let colors = bar.colors.isEmpty ? [color] : bar.colors
        switch style {
        case .range:
            let width = max(1, min(8, slotWidth - 4))
            let drawable = size.height - Self.padding * 2
            let top = Self.padding + drawable - bar.high * drawable
            let bottom = Self.padding + drawable - bar.low * drawable
            let height = max(1, bottom - top)
            let rect = CGRect(
                x: slotWidth * CGFloat(bar.slot) + (slotWidth - width) / 2,
                y: top,
                width: width,
                height: height
            )
            let radius = min(width / 2, height / 2)
            context.fill(
                Path(roundedRect: rect, cornerRadius: radius),
                with: Self.shading(colors, from: rect.minY, to: rect.maxY)
            )
        case .amount, .hourlyAmount:
            let isHourly = style == .hourlyAmount
            let width = max(1, min(16, slotWidth - (isHourly ? 2 : 4)))
            let floor = isHourly ? size.height : size.height - Self.padding
            let drawable = floor - Self.padding
            let center = slotWidth * (CGFloat(bar.slot) + 0.5)
            var layer = context
            layer.opacity = Self.amountOpacity
            guard bar.high > 0 else {
                let dot = CGRect(
                    x: center - Self.dotRadius,
                    y: floor - Self.dotRadius * 2,
                    width: Self.dotRadius * 2,
                    height: Self.dotRadius * 2
                )
                layer.fill(Path(ellipseIn: dot), with: .color(colors[0]))
                return
            }
            let height = max(1, bar.high * drawable)
            let rect = CGRect(x: center - width / 2, y: floor - height, width: width, height: height)
            layer.fill(
                TopRoundedRectangle(cornerRadius: width / 4).path(in: rect),
                with: Self.shading(colors, from: rect.minY, to: rect.maxY)
            )
        }
    }

    /// The colours evenly spread from `top` to `bottom`.
    private static func shading(_ colors: [Color], from top: CGFloat, to bottom: CGFloat) -> GraphicsContext.Shading {
        guard colors.count > 1 else {
            return .color(colors.first ?? .clear)
        }
        return .linearGradient(
            Gradient(colors: colors),
            startPoint: CGPoint(x: 0, y: top),
            endPoint: CGPoint(x: 0, y: bottom)
        )
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAForecastGraph(
            chart: .bars(
                [
                    HAForecastBar(slot: 0, low: 0.3, high: 1, colors: [.orange, .yellow, .green]),
                    HAForecastBar(slot: 1, low: 0, high: 0.6, colors: [.green, .teal, .blue]),
                    HAForecastBar(slot: 2, low: 0.2, high: 0.8, colors: [.yellow, .green, .teal]),
                ],
                style: .range,
                slots: 3
            ),
            labels: .even(["M", "T", "W"]),
            color: .haPrimary
        )
        HAForecastGraph(
            chart: .bars(
                [HAForecastBar(slot: 0, high: 0.5), HAForecastBar(slot: 1, high: 0), HAForecastBar(slot: 2, high: 1)],
                style: .amount,
                slots: 3
            ),
            labels: .even(["M", "T", "W"]),
            color: .blue
        )
        HAForecastGraph(
            chart: .line(
                points: [CGPoint(x: 0, y: 0.6), CGPoint(x: 0.5, y: 0.2), CGPoint(x: 1, y: 0.5)],
                baseline: 1,
                colors: [.orange, .yellow, .teal]
            ),
            labels: .justified(["10", "16", "22", "04"]),
            color: .haPrimary
        )
        HAForecastGraph(chart: .message("No forecast data available"), color: .haPrimary)
    }
    .padding()
}

extension HAForecastGraph: FrontendComponent {
    public static var frontendComponentName: String { "hui-temperature-forecast-card-feature" }
    public static var frontendComponentVersion: String { "2026-12-18" }
}

#endif
