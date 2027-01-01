#if os(tvOS)
import SwiftUI

/// The `energy-devices-graph` card: what each device used, the most first, with its name and its figure beside
/// its bar.
struct TVEnergyDevicesView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardEnergyCard
    let data: TVEnergyData
    let writer: TVEnergyWriter

    var body: some View {
        let entries = entries
        let most = entries.flatMap { [$0.value, $0.compareValue ?? 0] }.max() ?? 0
        TVPanel {
            VStack(alignment: .leading, spacing: 18) {
                if let title = card.options.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                if most <= 0 {
                    TVCardText(text: writer.strings.noData, isSecondary: true)
                        .font(.system(size: 27))
                } else {
                    // Names and bars line up, however long the names are.
                    Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 16) {
                        ForEach(Array(entries.enumerated()), id: \.offset) { _, entry in
                            row(entry, most: most)
                        }
                    }
                }
            }
        }
    }

    private func row(_ entry: EnergyDeviceTotal, most: Double) -> some View {
        GridRow {
            TVCardText(text: writer.text(entry.label))
                .font(.system(size: 26))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: 260, alignment: .leading)
            VStack(alignment: .leading, spacing: 6) {
                bar(entry.value / most, color: theme.deviceColor(entry.paletteIndex), height: 24)
                if let compared = entry.compareValue {
                    bar(compared / most, color: theme.deviceColor(entry.paletteIndex).opacity(0.45), height: 12)
                }
            }
            TVCardText(text: writer.amount(entry.value, unit: "kWh"))
                .font(.system(size: 26, weight: .medium).monospacedDigit())
                .lineLimit(1)
                .gridColumnAlignment(.trailing)
        }
        .frame(minHeight: 40)
    }

    private func bar(_ share: Double, color: Color, height: CGFloat) -> some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: height / 4, style: .continuous)
                .fill(color)
                .frame(width: max(geometry.size.width * share, 6))
        }
        .frame(height: height)
    }

    private var entries: [EnergyDeviceTotal] {
        EnergyDevicesTotals(
            preferences: context.energyPreferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            hidesCompoundStatistics: card.options.hidesCompoundStats == true,
            maxDevices: card.options.maxDevices
        ).entries.filter { $0.value > 0 || ($0.compareValue ?? 0) > 0 }
    }
}
#endif
