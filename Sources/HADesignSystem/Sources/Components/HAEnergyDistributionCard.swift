#if !os(watchOS)
import HAIconic
import SwiftUI

/// Where the home's energy came from and where it went, drawn as the frontend's
/// `hui-energy-distribution-card`: 80pt circles for each source around the home, the lines between
/// them in each flow's colour, dots running along the lines that carried energy, and a ring around
/// the home split by where its energy came from.
///
/// Geometry is the frontend's, number for number: rows at most 500pt wide with their circles
/// pushed to the edges, a 130pt top row (low-carbon, solar, gas or water), a 100pt row for grid and
/// home, a 110pt bottom row (battery, and water when there is also gas), and the line box laid over
/// them — `calc(100% − 160px)` wide up to 340pt, 130pt tall above the bottom edge (140pt tall and
/// lifted 100pt when there is a bottom row), with the SVG path data at `xMidYMid slice`. The
/// diagram stays left to right in right-to-left languages, as the frontend's does.
public struct HAEnergyDistributionCard: View {
    /// One source or sink, with the figure already formatted. Only for the summary form of
    /// ``init(title:sources:consumption:)``.
    public struct Item: Identifiable, Sendable {
        public var id: String { name }
        public let name: String
        public let icon: MaterialDesignIcons
        public let value: String
        public let color: Color

        public init(name: String, icon: MaterialDesignIcons, value: String, color: Color) {
            self.name = name
            self.icon = icon
            self.value = value
            self.color = color
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    private let title: String?
    private let sources: [Item]
    private let consumption: Item?

    private let labels: HAEnergyDistributionLabels?
    private let home: String
    private let homeRing: HAEnergyDistributionHomeRing
    private let grid: HAEnergyDistributionGrid?
    private let solar: String?
    private let battery: HAEnergyDistributionBattery?
    private let gas: String?
    private let water: String?
    private let lowCarbon: String?
    private let flows: HAEnergyDistributionFlows
    private let onLowCarbon: (() -> Void)?

    /// The diagram.
    ///
    /// - Parameters:
    ///   - labels: The words beside the circles.
    ///   - home: What the home used, formatted.
    ///   - homeRing: How the ring around the home is split; a plain border without solar or
    ///     low-carbon shares.
    ///   - grid: The grid circle, or `nil` without a grid source.
    ///   - solar: Solar production, or `nil` without solar.
    ///   - battery: The battery circle, or `nil` without batteries.
    ///   - gas: Gas used, or `nil` without gas. Takes the top right slot.
    ///   - water: Water used, or `nil` without water. Top right without gas, bottom right with it.
    ///   - lowCarbon: Low-carbon energy from the grid, or `nil` without a carbon-intensity entity.
    ///   - flows: What moved along each line, for the dots.
    ///   - onLowCarbon: A tap on the low-carbon circle, which the frontend links to Electricity
    ///     Maps.
    public init(
        title: String? = nil,
        labels: HAEnergyDistributionLabels,
        home: String,
        homeRing: HAEnergyDistributionHomeRing = .init(),
        grid: HAEnergyDistributionGrid? = nil,
        solar: String? = nil,
        battery: HAEnergyDistributionBattery? = nil,
        gas: String? = nil,
        water: String? = nil,
        lowCarbon: String? = nil,
        flows: HAEnergyDistributionFlows = .init(),
        onLowCarbon: (() -> Void)? = nil
    ) {
        self.title = title
        self.labels = labels
        self.home = home
        self.homeRing = homeRing
        self.grid = grid
        self.solar = solar
        self.battery = battery
        self.gas = gas
        self.water = water
        self.lowCarbon = lowCarbon
        self.flows = flows
        self.onLowCarbon = onLowCarbon
        self.sources = []
        self.consumption = nil
    }

    /// A summary of the same figures — each source in a row over the home's total — for callers
    /// that have no flows to draw.
    ///
    /// - Parameter consumption: The home's total, drawn apart from the sources because everything
    ///   else flows into it.
    public init(title: String? = nil, sources: [Item], consumption: Item) {
        self.title = title
        self.sources = sources
        self.consumption = consumption
        self.labels = nil
        self.home = consumption.value
        self.homeRing = .init()
        self.grid = nil
        self.solar = nil
        self.battery = nil
        self.gas = nil
        self.water = nil
        self.lowCarbon = nil
        self.flows = .init()
        self.onLowCarbon = nil
    }

    // MARK: Layout constants

    private static var circle: CGFloat { HAEnergyDistributionCircle<EmptyView>.diameter }
    /// `.spacer`, and a circle with its 4px margin.
    private static var slot: CGFloat { 84 }
    private static var labelHeight: CGFloat { 20 }
    private static var connectorHeight: CGFloat { 30 }
    private static var topRowHeight: CGFloat { 130 }
    private static var middleRowHeight: CGFloat { 100 }
    private static var bottomRowHeight: CGFloat { 110 }

    private var hasTopRow: Bool { lowCarbon != nil || solar != nil || gas != nil || water != nil }
    private var hasBottomRow: Bool { battery != nil || (gas != nil && water != nil) }

    public var body: some View {
        HACard(header: title) {
            if let consumption {
                VStack(spacing: DesignSystem.Spaces.two) {
                    HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
                        ForEach(sources) { source in
                            VStack(spacing: DesignSystem.Spaces.half) {
                                HAEnergyDistributionCircle(icon: source.icon, borderColor: source.color) {
                                    Text(source.value)
                                }
                                Text(source.name)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    VStack(spacing: DesignSystem.Spaces.half) {
                        HAEnergyDistributionCircle(icon: consumption.icon, borderColor: consumption.color) {
                            Text(consumption.value)
                        }
                        Text(consumption.name)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, DesignSystem.Spaces.two)
                .padding(.bottom, DesignSystem.Spaces.two)
                .padding(.top, title == nil ? DesignSystem.Spaces.two : 0)
            } else if let labels {
                diagram(labels: labels)
            }
        }
    }

    // swiftlint:disable:next function_body_length cyclomatic_complexity
    private func diagram(labels: HAEnergyDistributionLabels) -> some View {
        let solarColor = FrontendColors.energySolarColor.color
        let gasColor = FrontendColors.energyGasColor.color
        let waterColor = FrontendColors.energyWaterColor.color
        let lowCarbonColor = FrontendColors.energyNonFossilColor.color
        let consumptionColor = FrontendColors.energyGridConsumptionColor.color
        let returnColor = FrontendColors.energyGridReturnColor.color
        let batteryInColor = FrontendColors.energyBatteryInColor.color
        let batteryOutColor = FrontendColors.energyBatteryOutColor.color
        let secondary = Color(uiColor: .secondaryLabel)

        return VStack(spacing: .zero) {
            if hasTopRow {
                HStack(alignment: .top, spacing: .zero) {
                    if let lowCarbon {
                        VStack(spacing: .zero) {
                            Text(labels.lowCarbon)
                                .font(.system(size: 12))
                                .foregroundStyle(secondary)
                                .lineLimit(1)
                                .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                            HAEnergyDistributionCircle(
                                icon: .leafIcon,
                                iconColor: lowCarbonColor,
                                borderColor: lowCarbonColor
                            ) {
                                Text(lowCarbon)
                            }
                            .contentShape(Circle())
                            .modify { circle in
                                if let onLowCarbon {
                                    circle
                                        .onTapGesture(perform: onLowCarbon)
                                        .accessibilityAddTraits(.isLink)
                                } else {
                                    circle
                                }
                            }
                            HAEnergyFlowCanvas(lines: [
                                .init(id: "low-carbon", path: Self.connector(downwards: true), color: lowCarbonColor),
                            ])
                            .frame(width: Self.circle, height: Self.connectorHeight)
                        }
                        .frame(width: Self.slot, alignment: .leading)
                    } else {
                        Color.clear.frame(width: Self.slot, height: 1)
                    }
                    Spacer(minLength: .zero)
                    if let solar {
                        VStack(spacing: .zero) {
                            Text(labels.solar)
                                .font(.system(size: 12))
                                .foregroundStyle(secondary)
                                .lineLimit(1)
                                .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                            HAEnergyDistributionCircle(icon: .solarPowerIcon, borderColor: solarColor) {
                                Text(solar)
                            }
                        }
                        .frame(width: Self.slot + 4)
                    } else if gas != nil || water != nil {
                        Color.clear.frame(width: Self.slot, height: 1)
                    }
                    Spacer(minLength: .zero)
                    if gas != nil || water != nil {
                        let isGas = gas != nil
                        let color = isGas ? gasColor : waterColor
                        VStack(spacing: .zero) {
                            Text(isGas ? labels.gas : labels.water)
                                .font(.system(size: 12))
                                .foregroundStyle(secondary)
                                .lineLimit(1)
                                .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                            HAEnergyDistributionCircle(icon: isGas ? .fireIcon : .waterIcon, borderColor: color) {
                                Text(gas ?? water ?? "")
                            }
                            HAEnergyFlowCanvas(
                                lines: [.init(id: "flow", path: Self.connector(downwards: true), color: color)],
                                dots: HAEnergyDistributionFlows.hasFlow(isGas ? flows.gas : flows.water)
                                    ? [.init(line: "flow", color: color, duration: 2)]
                                    : []
                            )
                            .frame(width: Self.circle, height: Self.connectorHeight)
                        }
                        .frame(width: Self.slot, alignment: .trailing)
                    } else {
                        Color.clear.frame(width: Self.slot, height: 1)
                    }
                }
                .frame(height: Self.topRowHeight, alignment: .top)
            }

            HStack(alignment: .top, spacing: .zero) {
                if let grid {
                    VStack(spacing: .zero) {
                        HAEnergyDistributionCircle(icon: .transmissionTowerIcon, borderColor: consumptionColor) {
                            if let returned = grid.returned {
                                HStack(spacing: .zero) {
                                    MaterialDesignIconsImage(icon: .arrowLeftIcon, size: 12)
                                        .padding(.bottom, DesignSystem.Spaces.micro)
                                    Text(returned)
                                }
                                .foregroundStyle(returnColor)
                            }
                            HStack(spacing: .zero) {
                                if grid.returned != nil {
                                    MaterialDesignIconsImage(icon: .arrowRightIcon, size: 12)
                                        .padding(.bottom, DesignSystem.Spaces.micro)
                                }
                                Text(grid.imported)
                            }
                            .foregroundStyle(consumptionColor)
                        }
                        Text(labels.grid)
                            .font(.system(size: 12))
                            .foregroundStyle(secondary)
                            .lineLimit(1)
                            .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                    }
                    .frame(width: Self.circle)
                } else {
                    Color.clear.frame(width: Self.slot, height: Self.middleRowHeight)
                }
                Spacer(minLength: .zero)
                VStack(spacing: .zero) {
                    HAEnergyDistributionCircle(
                        icon: .homeIcon,
                        borderColor: homeRing.isDrawn ? nil : Color.haPrimary
                    ) {
                        Text(home)
                    }
                    .overlay {
                        if homeRing.isDrawn {
                            ZStack {
                                ForEach(Array(homeRing.arcs.enumerated()), id: \.offset) { _, arc in
                                    Circle()
                                        .trim(from: arc.from, to: arc.to)
                                        .stroke(
                                            {
                                                switch arc.kind {
                                                case .solar: solarColor
                                                case .battery: batteryOutColor
                                                case .lowCarbon: lowCarbonColor
                                                case .grid: consumptionColor
                                                }
                                            }(),
                                            lineWidth: 4
                                        )
                                }
                            }
                            // r = 38 in the 80px box, under a 4px stroke.
                            .padding(DesignSystem.Spaces.micro)
                            .animation(reducesMotion ? nil : .easeInOut(duration: 0.4), value: homeRing)
                        }
                    }
                    if gas == nil || water == nil {
                        Text(labels.home)
                            .font(.system(size: 12))
                            .foregroundStyle(secondary)
                            .lineLimit(1)
                            .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                    }
                }
                .frame(width: Self.circle)
            }
            .frame(height: Self.middleRowHeight, alignment: .top)

            if hasBottomRow {
                HStack(alignment: .top, spacing: .zero) {
                    Color.clear.frame(width: Self.slot, height: 1)
                    Spacer(minLength: .zero)
                    if let battery {
                        VStack(spacing: .zero) {
                            HAEnergyDistributionCircle(
                                icon: battery.icon,
                                iconText: battery.stateOfCharge,
                                borderColor: batteryOutColor
                            ) {
                                HStack(spacing: .zero) {
                                    MaterialDesignIconsImage(icon: .arrowDownIcon, size: 12)
                                        .padding(.bottom, DesignSystem.Spaces.micro)
                                    Text(battery.charged)
                                }
                                .foregroundStyle(batteryInColor)
                                HStack(spacing: .zero) {
                                    MaterialDesignIconsImage(icon: .arrowUpIcon, size: 12)
                                        .padding(.bottom, DesignSystem.Spaces.micro)
                                    Text(battery.discharged)
                                }
                                .foregroundStyle(batteryOutColor)
                            }
                            Text(labels.battery)
                                .font(.system(size: 12))
                                .foregroundStyle(secondary)
                                .lineLimit(1)
                                .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                        }
                        // `height: 110px; justify-content: flex-end`.
                        .frame(width: Self.circle, height: Self.bottomRowHeight, alignment: .bottom)
                    } else {
                        Color.clear.frame(width: Self.slot, height: 1)
                    }
                    Spacer(minLength: .zero)
                    if gas != nil, let water {
                        VStack(spacing: .zero) {
                            HAEnergyFlowCanvas(
                                lines: [.init(id: "water", path: Self.connector(downwards: false), color: waterColor)],
                                dots: HAEnergyDistributionFlows.hasFlow(flows.water)
                                    ? [.init(line: "water", color: waterColor, duration: 2)]
                                    : []
                            )
                            .frame(width: Self.circle, height: Self.connectorHeight)
                            HAEnergyDistributionCircle(icon: .waterIcon, borderColor: waterColor) {
                                Text(water)
                            }
                            Text(labels.water)
                                .font(.system(size: 12))
                                .foregroundStyle(secondary)
                                .lineLimit(1)
                                .frame(maxWidth: Self.circle, minHeight: Self.labelHeight, maxHeight: Self.labelHeight)
                        }
                        // `.water.bottom`: lifted 20px so its connector meets the home circle.
                        .offset(y: -20)
                        .frame(width: Self.slot, alignment: .trailing)
                    } else {
                        Color.clear.frame(width: Self.slot, height: 1)
                    }
                }
                .frame(height: Self.bottomRowHeight, alignment: .top)
            }
        }
        .frame(maxWidth: 500)
        .frame(maxWidth: .infinity)
        .overlay {
            GeometryReader { proxy in
                let width = proxy.size.width
                let flowWidth = max(min(width - 160, 340), 0)
                let flowHeight: CGFloat = hasBottomRow ? 140 : 130
                let flowBottom = proxy.size.height - (hasBottomRow ? 100 : 0)
                HAEnergyFlowCanvas(
                    viewBox: CGRect(x: 0, y: 0, width: 100, height: 100),
                    lines: flowLines(
                        consumptionColor: consumptionColor,
                        returnColor: returnColor,
                        solarColor: solarColor,
                        batteryInColor: batteryInColor,
                        batteryOutColor: batteryOutColor
                    ),
                    dots: flowDots(
                        consumptionColor: consumptionColor,
                        returnColor: returnColor,
                        solarColor: solarColor,
                        batteryInColor: batteryInColor,
                        batteryOutColor: batteryOutColor
                    )
                )
                .frame(width: flowWidth, height: flowHeight)
                .position(x: width / 2, y: flowBottom - flowHeight / 2)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.bottom, DesignSystem.Spaces.two)
        .padding(.top, title == nil ? DesignSystem.Spaces.two : 0)
        .environment(\.layoutDirection, .leftToRight)
    }

    // MARK: Flow paths (`hui-energy-distribution-card` L815-885)

    /// The 80×30 connector under gas and over the bottom water circle: `M40 0 v30` or `M40 30 v-30`.
    private static func connector(downwards: Bool) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 40, y: downwards ? 0 : 30))
            path.addLine(to: CGPoint(x: 40, y: downwards ? 30 : 0))
        }
    }

    private var hasSolar: Bool { solar != nil }
    private var hasBattery: Bool { battery != nil }
    private var hasGrid: Bool { grid != nil }
    private var hasReturn: Bool { grid?.returned != nil }

    private func flowLines(
        consumptionColor: Color,
        returnColor: Color,
        solarColor: Color,
        batteryInColor: Color,
        batteryOutColor: Color
    ) -> [HAEnergyFlowCanvas.Line] {
        var lines: [HAEnergyFlowCanvas.Line] = []
        if hasReturn, hasSolar {
            // M45,0 v15 c0,35 -10,30 -30,30 h-20 (or M47,0 v15 c0,40 -10,35 -30,35 h-20)
            let x: CGFloat = hasBattery ? 45 : 47
            let drop: CGFloat = hasBattery ? 35 : 40
            let end: CGFloat = hasBattery ? 30 : 35
            lines.append(.init(id: "return", path: Path { path in
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: 15))
                path.addCurve(
                    to: CGPoint(x: x - 30, y: 15 + end),
                    control1: CGPoint(x: x, y: 15 + drop),
                    control2: CGPoint(x: x - 10, y: 15 + end)
                )
                path.addLine(to: CGPoint(x: x - 50, y: 15 + end))
            }, color: returnColor))
        }
        if hasSolar {
            let x: CGFloat = hasBattery ? 55 : 53
            let drop: CGFloat = hasBattery ? 35 : 40
            let end: CGFloat = hasBattery ? 30 : 35
            lines.append(.init(id: "solar", path: Path { path in
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: 15))
                path.addCurve(
                    to: CGPoint(x: x + 30, y: 15 + end),
                    control1: CGPoint(x: x, y: 15 + drop),
                    control2: CGPoint(x: x + 10, y: 15 + end)
                )
                path.addLine(to: CGPoint(x: x + 50, y: 15 + end))
            }, color: solarColor))
        }
        if hasBattery {
            // M55,100 v-15 c0,-35 10,-30 30,-30 h20
            lines.append(.init(id: "battery-house", path: Path { path in
                path.move(to: CGPoint(x: 55, y: 100))
                path.addLine(to: CGPoint(x: 55, y: 85))
                path.addCurve(
                    to: CGPoint(x: 85, y: 55),
                    control1: CGPoint(x: 55, y: 50),
                    control2: CGPoint(x: 65, y: 55)
                )
                path.addLine(to: CGPoint(x: 105, y: 55))
            }, color: batteryOutColor))
            if hasGrid {
                // M45,100 v-15 c0,-35 -10,-30 -30,-30 h-20; coloured by which way energy went,
                // the primary text colour when it went neither way.
                let color: Color = if HAEnergyDistributionFlows.hasFlow(flows.batteryToGrid) {
                    returnColor
                } else if HAEnergyDistributionFlows.hasFlow(flows.gridToBattery) {
                    consumptionColor
                } else {
                    Color(uiColor: .label)
                }
                lines.append(.init(id: "battery-grid", path: Path { path in
                    path.move(to: CGPoint(x: 45, y: 100))
                    path.addLine(to: CGPoint(x: 45, y: 85))
                    path.addCurve(
                        to: CGPoint(x: 15, y: 55),
                        control1: CGPoint(x: 45, y: 50),
                        control2: CGPoint(x: 35, y: 55)
                    )
                    path.addLine(to: CGPoint(x: -5, y: 55))
                }, color: color))
            }
        }
        if hasBattery, hasSolar {
            lines.append(.init(id: "battery-solar", path: Path { path in
                path.move(to: CGPoint(x: 50, y: 0))
                path.addLine(to: CGPoint(x: 50, y: 100))
            }, color: batteryInColor))
        }
        if hasGrid {
            let y: CGFloat = hasBattery ? 50 : hasSolar ? 56 : 53
            lines.append(.init(id: "grid", path: Path { path in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: 100, y: y))
            }, color: consumptionColor))
        }
        return lines
    }

    private func flowDots(
        consumptionColor: Color,
        returnColor: Color,
        solarColor: Color,
        batteryInColor: Color,
        batteryOutColor: Color
    ) -> [HAEnergyFlowCanvas.Dot] {
        let candidates: [(Double, String, Color, Bool)] = [
            (flows.solarToGrid, "return", returnColor, false),
            (flows.solarToHome, "solar", solarColor, false),
            (flows.gridToHome, "grid", consumptionColor, false),
            (flows.homeToGrid, "grid", returnColor, true),
            (flows.solarToBattery, "battery-solar", batteryInColor, false),
            (flows.batteryToHome, "battery-house", batteryOutColor, false),
            (flows.gridToBattery, "battery-grid", consumptionColor, true),
            (flows.batteryToGrid, "battery-grid", returnColor, false),
        ]
        return candidates.compactMap { value, line, color, reverse in
            guard HAEnergyDistributionFlows.hasFlow(value) else { return nil }
            return .init(line: line, color: color, duration: flows.duration(for: value), reverse: reverse)
        }
    }
}

private let sampleLabels = HAEnergyDistributionLabels(
    lowCarbon: "Low-carbon",
    solar: "Solar",
    gas: "Gas",
    water: "Water",
    grid: "Grid",
    battery: "Battery",
    home: "Home"
)

#Preview("Everything") {
    ScrollView {
        HAEnergyDistributionCard(
            title: "Energy distribution",
            labels: sampleLabels,
            home: "2.82 kWh",
            homeRing: .init(solar: 0, battery: 0.04, grid: 0.96),
            grid: .init(imported: "2.7 kWh", returned: "0 kWh"),
            solar: "0 kWh",
            battery: .init(charged: "0 kWh", discharged: "0.12 kWh"),
            gas: "0.02 m³",
            water: "1.8 L",
            flows: .init(gridToHome: 2.7, batteryToHome: 0.12, gas: 0.02, water: 1.8)
        )
        .padding(DesignSystem.Spaces.one)
    }
    .background(Color.haNeutralQuietFill)
}

#Preview("Grid and solar") {
    HAEnergyDistributionCard(
        title: "Energy distribution",
        labels: sampleLabels,
        home: "21.7 kWh",
        homeRing: .init(solar: 0.6, lowCarbon: 0.15, grid: 0.25),
        grid: .init(imported: "6.1 kWh", returned: "3.2 kWh"),
        solar: "18.4 kWh",
        lowCarbon: "1.2 kWh",
        flows: .init(gridToHome: 6.1, solarToHome: 15.2, solarToGrid: 3.2)
    )
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

#Preview("Summary") {
    HAEnergyDistributionCard(
        title: "Energy distribution",
        sources: [
            .init(name: "Solar", icon: .solarPowerIcon, value: "12.4 kWh", color: .haWarningColor),
            .init(name: "Grid", icon: .transmissionTowerIcon, value: "6.1 kWh", color: .haPrimary),
        ],
        consumption: .init(name: "Home", icon: .homeIcon, value: "18.5 kWh", color: .haPrimary)
    )
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAEnergyDistributionCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
