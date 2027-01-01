#if os(tvOS)
import SwiftUI

/// One of the four energy gauges. The one of the grid has a needle, whose middle means as much was returned as
/// was taken; the others are filled as far as they say.
struct TVEnergyGaugeView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let kind: EnergyGaugeKind
    let data: TVEnergyData
    let writer: TVEnergyWriter

    var body: some View {
        let gauge = EnergyGauge(
            kind,
            preferences: context.energyPreferences,
            changes: data.changes,
            carbonSignal: carbonSignal
        )
        if !gauge.isHidden {
            TVPanel {
                VStack(spacing: 10) {
                    if let value = gauge.value {
                        arc(gauge, value: value)
                    }
                    TVCardText(text: gauge.text.map(writer.strings.gauge) ?? "", isSecondary: gauge.value != nil)
                        .font(.system(size: 25))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, minHeight: 216)
            }
        }
    }

    private func arc(_ gauge: EnergyGauge, value: Double) -> some View {
        let isGrid = kind == .gridNeutrality
        let text = isGrid ? writer.amount(gauge.netEnergy ?? 0, unit: "kWh") : "\(Int(value.rounded())) %"
        return ZStack(alignment: .bottom) {
            if isGrid {
                TVGaugeArc(from: 0, to: 0.5)
                    .stroke(theme.color(EnergySourcesTableCategory.gridReturn), style: TVGaugeArc.style)
                TVGaugeArc(from: 0.5, to: 1)
                    .stroke(theme.color(EnergySourcesTableCategory.gridConsumption), style: TVGaugeArc.style)
                TVGaugeNeedle(share: (value + 1) / 2)
                    .fill(theme.color(.primaryText))
            } else {
                TVGaugeArc(from: 0, to: 1)
                    .stroke(theme.color(.primaryText).opacity(0.14), style: TVGaugeArc.style)
                TVGaugeArc(from: 0, to: min(max(value / 100, 0), 1))
                    .stroke(theme.color(gauge.severity), style: TVGaugeArc.style)
            }
            TVCardText(text: text)
                .font(.system(size: 36, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                // Between the ends of the needle.
                .frame(width: 150)
        }
        .frame(width: 256, height: 134)
    }

    /// Whether the server has the carbon signal the low-carbon gauge reads.
    private var carbonSignal: EnergyCarbonSignal {
        guard let entry = context.hass.entities.values.first(where: { $0.platform == "co2signal" }) else {
            return .none
        }
        return context.states.entity(entry.entityId) == nil ? .withoutState : .available
    }
}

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

/// What points at a place on the arc, from outside the text in its middle.
struct TVGaugeNeedle: Shape {
    let share: Double

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.maxY)
        let radius = min(rect.width / 2, rect.height)
        let angle = Double.pi * (1 + share)
        func point(_ distance: CGFloat, _ offset: Double) -> CGPoint {
            CGPoint(x: centre.x + distance * cos(angle + offset), y: centre.y + distance * sin(angle + offset))
        }
        return Path { path in
            path.addLines([
                point(radius + 2, 0),
                point(radius - TVGaugeArc.width - 16, -0.11),
                point(radius - TVGaugeArc.width - 16, 0.11),
            ])
            path.closeSubpath()
        }
    }
}
#endif
