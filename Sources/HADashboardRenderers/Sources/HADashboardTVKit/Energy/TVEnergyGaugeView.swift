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
#endif
