#if !os(watchOS)
import HAIconic
import SwiftUI

/// The energy each device used over the period, drawn as the frontend's
/// `hui-energy-devices-graph-card`: horizontal bars with the devices' names down the side and a
/// value axis named after the unit, or a donut with each device's name beside its slice and the
/// total in the middle, over a legend whose entries hide and show slices. A button in the header,
/// turned a quarter, switches between the two.
///
/// Bars are 20pt tall (10pt with the compared period's bar under each), rounded 4pt at their ends;
/// the donut runs from 40% to 70% of the smaller half-side (50%–70%, with the compared period in a
/// 30%–50% ring inside it), names hidden on slices under 15°. The chart is `max(300, 28 × devices +
/// 50)` points tall (`100` instead of `300` without the donut).
public struct HAEnergyDevicesChart: View {
    @Environment(\.locale) private var locale
    private let title: String?
    private let items: [HAEnergyDevicesChartItem]
    private let unit: String
    private let totalLabel: String
    private let totalText: (Double) -> String
    private let changeChartTypeLabel: String
    private let modes: [HAEnergyDevicesChartMode]
    @Binding private var mode: HAEnergyDevicesChartMode
    @Binding private var hidden: Set<String>
    private let onDevice: ((HAEnergyDevicesChartItem) -> Void)?

    /// - Parameters:
    ///   - items: The devices, largest first, already cut to `max_devices`.
    ///   - unit: The value axis' name, "kWh".
    ///   - totalLabel: Over the donut's total, "Total".
    ///   - totalText: Writes the total of the slices still shown, with its unit.
    ///   - changeChartTypeLabel: What the mode button is read out as, "Change chart type".
    ///   - modes: The modes on offer; the button shows only with more than one.
    ///   - mode: The mode shown, for the caller to keep.
    ///   - hidden: The devices switched off in the donut's legend.
    ///   - onDevice: A tap on a device's name, answered with its details.
    public init(
        title: String?,
        items: [HAEnergyDevicesChartItem],
        unit: String,
        totalLabel: String,
        totalText: @escaping (Double) -> String,
        changeChartTypeLabel: String,
        modes: [HAEnergyDevicesChartMode] = HAEnergyDevicesChartMode.allCases,
        mode: Binding<HAEnergyDevicesChartMode>,
        hidden: Binding<Set<String>>,
        onDevice: ((HAEnergyDevicesChartItem) -> Void)? = nil
    ) {
        self.title = title
        self.items = items
        self.unit = unit
        self.totalLabel = totalLabel
        self.totalText = totalText
        self.changeChartTypeLabel = changeChartTypeLabel
        self.modes = modes
        _mode = mode
        _hidden = hidden
        self.onDevice = onDevice
    }

    private var isComparing: Bool { items.contains { $0.compareValue != nil } }

    private var chartHeight: CGFloat {
        max(modes.contains(.pie) ? 300 : 100, CGFloat(items.count) * 28 + 50)
    }

    private var axis: HAValueAxis {
        HAValueAxis(values: [0] + items.map(\.value) + items.compactMap(\.compareValue))
    }

    public var body: some View {
        HAEnergyGraphCard(title: title) {
            if modes.count > 1 {
                Button {
                    let index = modes.firstIndex(of: mode) ?? 0
                    mode = modes[(index + 1) % modes.count]
                } label: {
                    MaterialDesignIconsImage(icon: mode == .pie ? .chartBarIcon : .chartDonutIcon, size: 24)
                        .rotationEffect(.degrees(90))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(changeChartTypeLabel))
                .padding(.vertical, -DesignSystem.Spaces.oneAndHalf)
                .padding(.trailing, -DesignSystem.Spaces.oneAndHalf)
            }
        } content: {
            switch mode {
            case .bar:
                barChart
            case .pie:
                VStack(spacing: .zero) {
                    pieChart
                    HAEnergyChartLegend(
                        items: items.map {
                            HAEnergyChartLegendItem(
                                id: $0.id,
                                name: $0.name,
                                color: $0.color.opacity(0.5),
                                value: $0.valueText,
                                isLabelTappable: $0.isTappable
                            )
                        },
                        hidden: $hidden,
                        onLabelTap: { legendItem in
                            if let item = items.first(where: { $0.id == legendItem.id }) {
                                onDevice?(item)
                            }
                        }
                    )
                }
            }
        }
    }

    // MARK: Bars

    private var barChart: some View {
        let axis = axis
        let marks = axis.marks.filter { $0 >= 0 }
        let upper = max(axis.upperBound, 0.000_001)
        let axisLabelHeight: CGFloat = 20
        return HStack(alignment: .top, spacing: 5) {
            // The category axis: names right-aligned against the bars, at most 100pt wide.
            VStack(alignment: .trailing, spacing: .zero) {
                ForEach(items) { item in
                    Text(item.name)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .label))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: 100, maxHeight: .infinity, alignment: .trailing)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if item.isTappable {
                                onDevice?(item)
                            }
                        }
                }
            }
            .fixedSize(horizontal: true, vertical: false)
            .padding(.bottom, axisLabelHeight)

            GeometryReader { proxy in
                let plotWidth = proxy.size.width
                let plotHeight = proxy.size.height - axisLabelHeight
                let band = items.isEmpty ? 0 : plotHeight / CGFloat(items.count)
                ZStack(alignment: .topLeading) {
                    ForEach(marks, id: \.self) { mark in
                        let x = plotWidth * CGFloat(mark / upper)
                        Color.haDivider
                            .frame(width: 1, height: plotHeight)
                            .position(x: x, y: plotHeight / 2)
                        Text(mark.formatted(.number.locale(locale)))
                            .font(.system(size: 12))
                            .foregroundStyle(Color(uiColor: .label))
                            .fixedSize()
                            .position(x: x, y: plotHeight + axisLabelHeight / 2)
                    }
                    // The category axis line.
                    Color(uiColor: .label)
                        .frame(width: 1, height: plotHeight)
                        .position(x: 0, y: plotHeight / 2)
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        let center = band * (CGFloat(index) + 0.5)
                        let barHeight: CGFloat = isComparing ? 10 : 20
                        bar(
                            width: plotWidth * CGFloat(max(item.value, 0) / upper),
                            height: barHeight,
                            fill: item.color.opacity(0.5),
                            border: item.color
                        )
                        .position(
                            x: plotWidth * CGFloat(max(item.value, 0) / upper) / 2,
                            y: isComparing ? center - barHeight / 2 : center
                        )
                        if let compare = item.compareValue {
                            bar(
                                width: plotWidth * CGFloat(max(compare, 0) / upper),
                                height: barHeight,
                                fill: item.color.opacity(0.2),
                                border: item.color.opacity(0.5)
                            )
                            .position(x: plotWidth * CGFloat(max(compare, 0) / upper) / 2, y: center + barHeight / 2)
                        }
                    }
                }
                .overlay(alignment: .bottomTrailing) {
                    // The value axis' name, past its end.
                    Text(unit)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .label))
                        .fixedSize()
                        .offset(x: 30, y: -axisLabelHeight - 2)
                }
            }
            .padding(.trailing, 40)
        }
        .padding(.top, 5)
        .frame(height: chartHeight)
        .environment(\.layoutDirection, .leftToRight)
    }

    /// A bar rounded at its far end only: the rounded rectangle runs a radius past the axis and is
    /// cut there.
    private func bar(width: CGFloat, height: CGFloat, fill: Color, border: Color) -> some View {
        let radius = DesignSystem.CornerRadius.half
        return RoundedRectangle(cornerRadius: radius)
            .fill(fill)
            .overlay {
                RoundedRectangle(cornerRadius: radius).strokeBorder(border, lineWidth: 1)
            }
            .frame(width: width + radius, height: height)
            .frame(width: width, height: height, alignment: .trailing)
            .clipped()
    }

    // MARK: Donut

    private var pieChart: some View {
        let shown = items.filter { !hidden.contains($0.id) && $0.value > 0 }
        let total = shown.reduce(0) { $0 + $1.value }
        let shownCompare = items.filter { !hidden.contains($0.id) && ($0.compareValue ?? 0) > 0 }
        let compareTotal = shownCompare.reduce(0) { $0 + ($1.compareValue ?? 0) }
        return GeometryReader { proxy in
            let size = proxy.size
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let base = min(size.width, size.height) / 2
            let outer = base * 0.7
            let inner = base * (isComparing ? 0.5 : 0.4)
            let slices = Self.slices(shown.map(\.value), total: total)
            let compareSlices = Self.slices(shownCompare.map { $0.compareValue ?? 0 }, total: compareTotal)
            ZStack {
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, item in
                    let slice = slices[index]
                    let path = Self.sector(center: center, inner: inner, outer: outer, from: slice.0, to: slice.1)
                    path.fill(item.color.opacity(0.5))
                    path.stroke(item.color, lineWidth: 1)
                }
                if isComparing {
                    ForEach(Array(shownCompare.enumerated()), id: \.element.id) { index, item in
                        let slice = compareSlices[index]
                        let path = Self.sector(
                            center: center,
                            inner: base * 0.3,
                            outer: base * 0.5,
                            from: slice.0,
                            to: slice.1
                        )
                        path.fill(item.color.opacity(0.2))
                        path.stroke(item.color.opacity(0.5), lineWidth: 1)
                    }
                }
                // Names outside the slices, on a leader line: 15pt out from the ring, 10pt across.
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, item in
                    let slice = slices[index]
                    if slice.1 - slice.0 >= 15 {
                        let mid = (slice.0 + slice.1) / 2
                        let radians = (mid - 90) * .pi / 180
                        let isRight = cos(radians) >= 0
                        let start = CGPoint(
                            x: center.x + cos(radians) * outer,
                            y: center.y + sin(radians) * outer
                        )
                        let bend = CGPoint(
                            x: center.x + cos(radians) * (outer + 15),
                            y: center.y + sin(radians) * (outer + 15)
                        )
                        let end = CGPoint(x: bend.x + (isRight ? 10 : -10), y: bend.y)
                        Path { path in
                            path.move(to: start)
                            path.addLine(to: bend)
                            path.addLine(to: end)
                        }
                        .stroke(item.color, lineWidth: 1)
                        // The room to the chart's edge, but never so little that a short name
                        // breaks mid-word (`overflow: break` wraps between words).
                        let labelWidth = max((isRight ? size.width - end.x : end.x) - 5, 96)
                        Text(item.name)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(uiColor: .label))
                            .multilineTextAlignment(isRight ? .leading : .trailing)
                            .frame(width: labelWidth, alignment: isRight ? .leading : .trailing)
                            .fixedSize(horizontal: false, vertical: true)
                            .position(
                                x: isRight ? end.x + 5 + labelWidth / 2 : end.x - 5 - labelWidth / 2,
                                y: end.y
                            )
                            .onTapGesture {
                                if item.isTappable {
                                    onDevice?(item)
                                }
                            }
                    }
                }
                VStack(spacing: .zero) {
                    Text(totalLabel)
                    Text(totalText(total))
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .lineSpacing(24 - 17)
                .multilineTextAlignment(.center)
                .frame(width: inner * 2 - 8)
                .position(center)
            }
        }
        .frame(height: chartHeight)
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Each value's span in degrees clockwise from twelve o'clock, as ECharts starts a pie at 90°.
    private static func slices(_ values: [Double], total: Double) -> [(Double, Double)] {
        guard total > 0 else { return values.map { _ in (0, 0) } }
        var start = 0.0
        return values.map { value in
            let end = start + value / total * 360
            defer { start = end }
            return (start, end)
        }
    }

    private static func sector(center: CGPoint, inner: CGFloat, outer: CGFloat, from: Double, to: Double) -> Path {
        Path { path in
            let start = Angle.degrees(from - 90)
            let end = Angle.degrees(to - 90)
            path.addArc(center: center, radius: outer, startAngle: start, endAngle: end, clockwise: false)
            path.addArc(center: center, radius: inner, startAngle: end, endAngle: start, clockwise: true)
            path.closeSubpath()
        }
    }
}

private let sampleDevices = [
    HAEnergyDevicesChartItem(
        id: "fridge",
        name: "Fridge",
        value: 0.18,
        valueText: "0.18 kWh",
        color: FrontendColors.color2.color
    ),
    HAEnergyDevicesChartItem(
        id: "washer",
        name: "Washer",
        value: 0.07,
        valueText: "0.07 kWh",
        color: FrontendColors.color1.color
    ),
    HAEnergyDevicesChartItem(
        id: "untracked",
        name: "Untracked consumption",
        value: 2.57,
        valueText: "2.57 kWh",
        color: FrontendColors.darkGreyColor.color,
        isTappable: false
    ),
]

#Preview("Bars") {
    HAEnergyDevicesChart(
        title: "Individual devices",
        items: Array(sampleDevices.prefix(2)),
        unit: "kWh",
        totalLabel: "Total",
        totalText: { String(format: "%.2f kWh", $0) },
        changeChartTypeLabel: "Change chart type",
        mode: .constant(.bar),
        hidden: .constant([])
    )
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

#Preview("Donut") {
    HAEnergyDevicesChart(
        title: "Individual devices",
        items: sampleDevices,
        unit: "kWh",
        totalLabel: "Total",
        totalText: { String(format: "%.2f kWh", $0) },
        changeChartTypeLabel: "Change chart type",
        mode: .constant(.pie),
        hidden: .constant([])
    )
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

extension HAEnergyDevicesChart: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-devices-graph-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
