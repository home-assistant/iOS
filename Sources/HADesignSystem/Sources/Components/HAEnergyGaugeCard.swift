#if !os(watchOS)
import HAIconic
import SwiftUI

/// One of the energy dashboard's gauge cards — grid neutrality, self-consumed solar,
/// self-sufficiency, low-carbon share — drawn as the frontend draws them with `ha-gauge`: a half
/// ring at most 250pt wide (viewBox −50 −50 100 55, radius 40, a 12-unit stroke) over a track in the
/// page background colour, the reading scaled to fill the well of the ring, the gauge's name under
/// it, and an info button in the corner that explains the figure.
///
/// Three forms, as in the frontend: a filled arc in a severity colour, a needle over coloured
/// levels (grid neutrality), and a sentence in place of the gauge when the figure could not be
/// worked out.
public struct HAEnergyGaugeCard: View {
    private enum Kind {
        case value(color: Color)
        case needle(levels: [HAGaugeLevel])
        case fallback(String)
    }

    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    private let kind: Kind
    private let value: Double
    private let min: Double
    private let max: Double
    private let valueText: String
    private let name: String
    private let info: String?

    /// A ring filled up to the value in `color`: the frontend's value gauges, 0–100 %.
    ///
    /// - Parameters:
    ///   - valueText: The reading with its unit, e.g. "4 %" or "4%" as the locale writes it.
    ///   - name: The line under the gauge, e.g. "Self-sufficiency".
    ///   - info: The explanation behind the info button; no button when `nil`.
    ///   - color: The severity colour for the value.
    public init(
        value: Double,
        min: Double = 0,
        max: Double = 100,
        valueText: String,
        name: String,
        info: String? = nil,
        color: Color
    ) {
        self.kind = .value(color: color)
        self.value = value
        self.min = min
        self.max = max
        self.valueText = valueText
        self.name = name
        self.info = info
    }

    /// A needle over coloured levels: the grid neutrality gauge, −1 (all exported) to 1 (all
    /// imported), purple left of zero and blue right of it.
    ///
    /// - Parameter levels: Where each colour starts. A level below the first is filled in with the
    ///   info colour, as `ha-gauge` does.
    public init(
        value: Double,
        min: Double = -1,
        max: Double = 1,
        valueText: String,
        name: String,
        info: String? = nil,
        levels: [HAGaugeLevel]
    ) {
        self.kind = .needle(levels: levels)
        self.value = value
        self.min = min
        self.max = max
        self.valueText = valueText
        self.name = name
        self.info = info
    }

    /// The sentence a gauge card shows when its figure could not be worked out, e.g. "You have
    /// not produced any solar energy".
    public init(fallback: String) {
        self.kind = .fallback(fallback)
        self.value = 0
        self.min = 0
        self.max = 1
        self.valueText = ""
        self.name = ""
        self.info = nil
    }

    /// The value's angle along the ring, 0° at the left end to 180° at the right.
    private func angle(_ value: Double) -> Double {
        guard max > min else { return 0 }
        return Swift.min(Swift.max((value - min) / (max - min), 0), 1) * 180
    }

    /// The ring from `from` to `to` degrees, in a gauge `width` wide: a polyline fine enough to read
    /// as an arc, so that trimming it sweeps along the ring.
    private static func arc(from: Double, to: Double, width: CGFloat) -> Path {
        let scale = width / 100
        return Path { path in
            let steps = Swift.max(Int((to - from) / 2), 1)
            for step in 0 ... steps {
                let degrees = from + (to - from) * Double(step) / Double(steps)
                let radians = degrees * .pi / 180
                let point = CGPoint(x: (50 - 40 * cos(radians)) * scale, y: (50 - 40 * sin(radians)) * scale)
                if step == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
        }
    }

    /// `M -34,-3 L -40,-1 A 1,1,0,0,0,-40,1 L -34,3 A 2,2,0,0,0,-34,-3 Z`, pointing at 0°, around the
    /// ring's centre.
    private static func needle(width: CGFloat) -> Path {
        let scale = width / 100
        func point(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: (50 + x) * scale, y: (50 + y) * scale)
        }
        return Path { path in
            path.move(to: point(-34, -3))
            path.addLine(to: point(-40, -1))
            for step in 1 ... 8 {
                let radians = (-90 - 180 * Double(step) / 8) * .pi / 180
                path.addLine(to: point(-40 + cos(radians), sin(radians)))
            }
            path.addLine(to: point(-34, 3))
            for step in 1 ... 16 {
                let radians = (90 - 180 * Double(step) / 16) * .pi / 180
                path.addLine(to: point(-34 + 3 * cos(radians), 3 * sin(radians)))
            }
            path.closeSubpath()
        }
    }

    /// The levels as `ha-gauge` draws them: sorted, and started with the info colour when the
    /// first does not start at the minimum.
    private func sortedLevels(_ levels: [HAGaugeLevel]) -> [HAGaugeLevel] {
        var sorted = levels.sorted { $0.level < $1.level }
        if let first = sorted.first, first.level != min {
            sorted.insert(HAGaugeLevel(level: min, color: .haInfoColor), at: 0)
        }
        return sorted
    }

    public var body: some View {
        HACard {
            if case let .fallback(text) = kind {
                Text(text)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .label))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: .zero) {
                    Color.clear
                        .aspectRatio(100 / 55, contentMode: .fit)
                        .frame(maxWidth: 250)
                        .overlay {
                            GeometryReader { proxy in
                                let width = proxy.size.width
                                let height = proxy.size.height
                                let stroke = StrokeStyle(lineWidth: 12 * width / 100, lineCap: .butt)
                                let shownAngle = angle(value)
                                ZStack(alignment: .topLeading) {
                                    Self.arc(from: 0, to: 180, width: width)
                                        .stroke(FrontendColors.primaryBackgroundColor.color, style: stroke)
                                    switch kind {
                                    case let .value(color):
                                        Self.arc(from: 0, to: 180, width: width)
                                            .trim(from: 0, to: shownAngle / 180)
                                            .stroke(color, style: stroke)
                                    case let .needle(levels):
                                        // Each level runs to the right end, the next drawn over it.
                                        ForEach(Array(sortedLevels(levels).enumerated()), id: \.offset) { _, level in
                                            Self.arc(from: angle(level.level), to: 180, width: width)
                                                .stroke(level.color, style: stroke)
                                        }
                                        ZStack {
                                            Self.needle(width: width)
                                                .fill(Color(uiColor: .label))
                                            Self.needle(width: width)
                                                .stroke(Color.haCardBackground, lineWidth: width / 100)
                                        }
                                        .rotationEffect(.degrees(shownAngle), anchor: UnitPoint(x: 0.5, y: 50 / 55))
                                    case .fallback:
                                        EmptyView()
                                    }
                                    // Scaled to fill a box 55% wide and 40% tall, 10% above the
                                    // bottom: the SVG `ha-gauge` fits around its text.
                                    Text(valueText)
                                        .font(.system(size: height * 0.4 / 1.17))
                                        .foregroundStyle(Color(uiColor: .label))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.05)
                                        .frame(width: width * 0.55, height: height * 0.4, alignment: .bottom)
                                        .position(x: width / 2, y: height * 0.7)
                                }
                                .animation(reducesMotion ? nil : .easeInOut(duration: 1), value: shownAngle)
                            }
                        }
                        .environment(\.layoutDirection, .leftToRight)
                    Text(name)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .label))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.top, DesignSystem.Spaces.one)
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .topTrailing) {
                    if let info {
                        MaterialDesignIconsImage(icon: .informationOutlineIcon, size: 24)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .haEnergyTooltip(info)
                            .padding(DesignSystem.Spaces.half)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

private let neutralityLevels = [
    HAGaugeLevel(level: -1, color: FrontendColors.energyGridReturnColor.color),
    HAGaugeLevel(level: 0, color: FrontendColors.energyGridConsumptionColor.color),
]

#Preview {
    Grid(horizontalSpacing: DesignSystem.Spaces.one, verticalSpacing: DesignSystem.Spaces.one) {
        GridRow {
            HAEnergyGaugeCard(
                value: 1,
                valueText: "2.7 kWh",
                name: "Net imported from the grid",
                info: "This card indicates your grid energy usage.",
                levels: neutralityLevels
            )
            HAEnergyGaugeCard(fallback: "You have not produced any solar energy")
        }
        GridRow {
            HAEnergyGaugeCard(
                value: 4,
                valueText: "4%",
                name: "Self-sufficiency",
                info: "This card indicates how much of the electricity consumed by your home came from on-site sources.",
                color: .haWarningColor
            )
            HAEnergyGaugeCard(
                value: 82,
                valueText: "82%",
                name: "Low-carbon electricity consumed",
                color: .haSuccessColor
            )
        }
    }
    .padding(DesignSystem.Spaces.one)
    .frame(width: 402)
    .background(Color.haNeutralQuietFill)
}

extension HAEnergyGaugeCard: FrontendComponent {
    /// The four energy gauge cards share one layout; the grid neutrality card stands for them.
    public static var frontendComponentName: String { "hui-energy-grid-neutrality-gauge-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
