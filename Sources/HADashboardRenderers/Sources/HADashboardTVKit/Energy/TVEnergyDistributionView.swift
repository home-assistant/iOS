#if os(tvOS)
import SwiftUI

/// The `energy-distribution` card: circles for the sources and the home with what each gave and took, and dots
/// that move along the lines between them the way the energy went.
struct TVEnergyDistributionView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject var states: DashboardStateStore

    let card: HADashboardEnergyCard
    let data: TVEnergyData
    /// Whether the period reaches now, when how full the batteries are is part of it.
    let includesNow: Bool
    let writer: TVEnergyWriter

    init(
        card: HADashboardEnergyCard,
        data: TVEnergyData,
        includesNow: Bool,
        writer: TVEnergyWriter,
        states: DashboardStateStore
    ) {
        self.card = card
        self.data = data
        self.includesNow = includesNow
        self.writer = writer
        self.states = states
    }

    /// Something that flows, and how many seconds a dot of it takes.
    private struct Stream {
        let path: Path
        let color: Color
        let duration: Double
        var isReversed = false
    }

    var body: some View {
        let values = values
        let layout = TVEnergyDistributionLayout(nodes: nodes(values))
        TVPanel {
            VStack(alignment: .leading, spacing: 18) {
                if let title = card.options.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                sheet(values, layout)
                    .frame(maxWidth: .infinity)
                TVCardText(text: writer.strings.distributionHint, isSecondary: true)
                    .font(.system(size: 25))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func sheet(_ values: EnergyDistributionValues, _ layout: TVEnergyDistributionLayout) -> some View {
        let size = CGSize(width: TVEnergyDistributionLayout.width, height: layout.height)
        return ZStack {
            lines(layout)
            dots(streams(values, layout))
            ForEach(Array(layout.nodes), id: \.self) { node in
                TVEnergyNodeView(
                    icon: icon(node, values),
                    texts: texts(node, values),
                    color: color(node),
                    ring: node == .home ? ring(values.homeArcs) : []
                )
                .position(layout.center(of: node))
            }
        }
        .frame(width: size.width, height: size.height)
        .modifier(TVFittedToWidth(size: size))
    }

    // MARK: - Lines and dots

    private func lines(_ layout: TVEnergyDistributionLayout) -> some View {
        Canvas { canvas, _ in
            let style = StrokeStyle(lineWidth: 4, lineCap: .round)
            // The line of the grid is under those that cross it, and two that share a line are drawn once.
            for flow in [
                EnergyDistributionFlow.gridToHome,
                .batteryToGrid,
                .solarToBattery,
                .batteryToHome,
                .solarToGrid,
                .solarToHome,
            ] {
                if let path = layout.path(of: flow) {
                    canvas.stroke(
                        path,
                        with: .color(theme.color(TVEnergyDistributionLayout.color(of: flow))),
                        style: style
                    )
                }
            }
            for node in [TVEnergyDistributionLayout.Node.lowCarbon, .gas, .water] {
                if let path = layout.path(from: node) {
                    canvas.stroke(path, with: .color(color(node)), style: style)
                }
            }
        }
    }

    @ViewBuilder private func dots(_ streams: [Stream]) -> some View {
        if !reduceMotion, !streams.isEmpty {
            TimelineView(.animation(minimumInterval: 1.0 / 30)) { timeline in
                Canvas { canvas, _ in
                    let now = timeline.date.timeIntervalSinceReferenceDate
                    for stream in streams {
                        let share = (now / stream.duration).truncatingRemainder(dividingBy: 1)
                        let place = max(stream.isReversed ? 1 - share : share, 0.001)
                        guard let point = stream.path.trimmedPath(from: 0, to: place).currentPoint else {
                            continue
                        }
                        canvas.fill(
                            Path(ellipseIn: CGRect(x: point.x - 9, y: point.y - 9, width: 18, height: 18)),
                            with: .color(stream.color)
                        )
                    }
                }
            }
            .accessibilityHidden(true)
        }
    }

    private func streams(_ values: EnergyDistributionValues, _ layout: TVEnergyDistributionLayout) -> [Stream] {
        let flows = values.dots.compactMap { dot in
            layout.path(of: dot.flow).map {
                Stream(
                    path: $0,
                    color: theme.color(TVEnergyDistributionLayout.color(of: dot.flow)),
                    duration: dot.duration,
                    isReversed: dot.flow.isReversed
                )
            }
        }
        let others: [(TVEnergyDistributionLayout.Node, Double?)] = [
            (.gas, values.gasUsage), (.water, values.waterUsage), (.lowCarbon, values.lowCarbonEnergy),
        ]
        return flows + others.compactMap { node, value in
            guard let value, value > 0, let path = layout.path(from: node) else {
                return nil
            }
            return Stream(path: path, color: color(node), duration: 2)
        }
    }

    // MARK: - Circles

    private var values: EnergyDistributionValues {
        EnergyDistributionValues(
            preferences: context.energyPreferences,
            changes: data.changes,
            includesNow: includesNow,
            entityReading: { entityId in
                states.entity(entityId).flatMap { entity in
                    Double(entity.state).map { ($0, entity.attributes.dictionary["unit_of_measurement"] as? String) }
                }
            }
        )
    }

    private func nodes(_ values: EnergyDistributionValues) -> Set<TVEnergyDistributionLayout.Node> {
        let present: [(TVEnergyDistributionLayout.Node, Bool)] = [
            (.home, true), (.grid, values.hasGrid), (.solar, values.hasSolar), (.battery, values.hasBattery),
            (.gas, values.hasGas), (.water, values.hasWater), (.lowCarbon, values.lowCarbonEnergy != nil),
        ]
        return Set(present.filter(\.1).map(\.0))
    }

    private func texts(_ node: TVEnergyDistributionLayout.Node, _ values: EnergyDistributionValues) -> [String] {
        func energy(_ value: Double?) -> String {
            writer.consumption(value, target: values.sharedUnit)
        }
        /// The unit is on the circles that have one figure.
        func short(_ value: Double?) -> String {
            energy(value).replacingOccurrences(of: " \(values.sharedUnit)", with: "")
        }
        let preferences = context.energyPreferences
        switch node {
        case .home:
            return [energy(values.homeConsumption)]
        case .grid:
            return values.hasReturn ? ["← \(short(values.returnedToGrid))", "→ \(short(values.fromGrid))"]
                : [energy(values.fromGrid)]
        case .solar:
            return [energy(values.solarProduction)]
        case .battery:
            return ["↓ \(short(values.batteryIn))", "↑ \(short(values.batteryOut))"]
        case .gas:
            return [writer.amount(
                values.gasUsage ?? 0,
                unit: data.unit(of: preferences.gasSources.map(\.statistic), fallback: "m³")
            )]
        case .water:
            return [writer.amount(
                values.waterUsage ?? 0,
                unit: data.unit(of: preferences.waterSources.map(\.statistic), fallback: "L")
            )]
        case .lowCarbon:
            return [energy(values.lowCarbonEnergy)]
        }
    }

    private func icon(
        _ node: TVEnergyDistributionLayout.Node,
        _ values: EnergyDistributionValues
    ) -> MaterialDesignIcons {
        switch node {
        case .home: .homeIcon
        case .grid: .transmissionTowerIcon
        case .solar: .solarPowerVariantIcon
        case .battery:
            switch values.batteryStateOfCharge {
            case let charge? where charge < 34: .batteryLowIcon
            case let charge? where charge < 67: .batteryMediumIcon
            default: .batteryHighIcon
            }
        case .gas: .fireIcon
        case .water: .waterIcon
        case .lowCarbon: .leafIcon
        }
    }

    private func color(_ node: TVEnergyDistributionLayout.Node) -> Color {
        switch node {
        case .home: theme.color(.primaryText)
        case .grid: theme.color(EnergySourcesTableCategory.gridConsumption)
        case .solar: theme.color(EnergySourcesTableCategory.solar)
        case .battery: theme.color(EnergySourcesTableCategory.batteryOut)
        case .gas: theme.color(EnergySourcesTableCategory.gas)
        case .water: theme.color(EnergySourcesTableCategory.water)
        case .lowCarbon: theme.color(of: "energy-non-fossil-color").map(Color.init) ?? .green
        }
    }

    /// Where what the home used came from.
    private func ring(_ arcs: EnergyDistributionHomeArcs) -> [(share: Double, color: Color)] {
        [
            (arcs.solar, color(.solar)), (arcs.battery, color(.battery)), (arcs.lowCarbon, color(.lowCarbon)),
            (arcs.grid, color(.grid)),
        ].compactMap { share, color in share.flatMap { $0 > 0 ? ($0, color) : nil } }
    }
}

/// One of the circles.
private struct TVEnergyNodeView: View {
    @Environment(\.dashboardTheme) private var theme

    let icon: MaterialDesignIcons
    let texts: [String]
    let color: Color
    /// The parts of its edge, for one that has several.
    let ring: [(share: Double, color: Color)]

    var body: some View {
        VStack(spacing: 2) {
            MaterialIcon(icon: icon, size: 40)
                .foregroundStyle(color)
            ForEach(texts, id: \.self) { text in
                Text(text)
                    .font(.system(size: 23, weight: .medium))
                    .foregroundStyle(theme.color(.primaryText))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(.horizontal, 12)
        .frame(width: TVEnergyDistributionLayout.radius * 2, height: TVEnergyDistributionLayout.radius * 2)
        .background { Circle().fill(theme.color(.card)) }
        .overlay {
            if ring.isEmpty {
                Circle().strokeBorder(color, lineWidth: 5)
            } else {
                ForEach(ring.indices, id: \.self) { index in
                    let start = ring.prefix(index).reduce(0) { $0 + $1.share }
                    Circle()
                        .inset(by: 4.5)
                        .trim(from: start, to: start + ring[index].share)
                        .stroke(ring[index].color, lineWidth: 9)
                        .rotationEffect(.degrees(-90))
                }
            }
        }
    }
}

/// Scales something of a fixed size to the width there is.
private struct TVFittedToWidth: ViewModifier {
    let size: CGSize

    /// No larger than this, where the card is as wide as the screen.
    private static let largest: CGFloat = 1.25

    func body(content: Content) -> some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / size.width, Self.largest)
            content
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading)
                .frame(maxWidth: .infinity)
        }
        .aspectRatio(size.width / size.height, contentMode: .fit)
        .frame(maxWidth: size.width * Self.largest)
    }
}
#endif
