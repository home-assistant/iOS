#if os(tvOS)
import SwiftUI

/// The `energy-sources-table` card: what each source measured and cost, and what that comes to. While two
/// periods are compared, the one before has columns of its own.
struct TVEnergySourcesTableView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardEnergyCard
    let data: TVEnergyData
    /// Whether the collection puts the sources of a kind together.
    let combines: Bool
    let writer: TVEnergyWriter

    var body: some View {
        let table = table
        TVPanel {
            VStack(alignment: .leading, spacing: 14) {
                if let title = card.options.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                Grid(alignment: .leading, horizontalSpacing: 28, verticalSpacing: 14) {
                    header(table)
                    ForEach(Array(table.rows.enumerated()), id: \.offset) { _, row in
                        if row.isTotal, row.colorIndex == nil {
                            Rectangle()
                                .fill(theme.color(.primaryText).opacity(0.14))
                                .frame(height: 1.5)
                        }
                        line(row, in: table)
                    }
                }
            }
        }
    }

    private func header(_ table: EnergySourcesTable) -> some View {
        let words = writer.strings
        return GridRow {
            TVCardText(text: words.source, isSecondary: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if table.showsCompare {
                figure(words.previousEnergy, isSecondary: true)
                if table.showsCosts {
                    figure(words.previousCost, isSecondary: true)
                }
            }
            figure(words.energy, isSecondary: true)
            if table.showsCosts {
                figure(words.cost, isSecondary: true)
            }
        }
        .font(.system(size: 24))
        .lineLimit(1)
    }

    private func line(_ row: EnergySourcesTableRow, in table: EnergySourcesTable) -> some View {
        GridRow {
            HStack(spacing: 16) {
                if let index = row.colorIndex, let category = row.category {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(theme.color(category, index: index))
                        .frame(width: 18, height: 18)
                }
                TVCardText(text: writer.text(row.label))
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if table.showsCompare {
                figure(row.compareEnergy.map { writer.amount($0, unit: row.unit) }, isSecondary: true)
                if table.showsCosts {
                    figure(row.compareCost.map(writer.money), isSecondary: true)
                }
            }
            figure(row.energy.map { writer.amount($0, unit: row.unit) })
            if table.showsCosts {
                figure(row.cost.map(writer.money))
            }
        }
        .font(.system(size: 27, weight: row.isTotal ? .semibold : .regular).monospacedDigit())
        .lineLimit(1)
        .frame(minHeight: 36)
    }

    private func figure(_ text: String?, isSecondary: Bool = false) -> some View {
        TVCardText(text: text ?? "", isSecondary: isSecondary)
            .gridColumnAlignment(.trailing)
    }

    private var table: EnergySourcesTable {
        let preferences = context.energyPreferences
        return EnergySourcesTable(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            info: data.info,
            types: card.options.types.map { $0.map { EnergySourceKind(rawValue: $0) ?? .unknown } },
            onlyTotals: card.options.showsOnlyTotals == true,
            combine: card.options.combinesSources ?? combines,
            gasUnit: data.unit(of: preferences.gasSources.map(\.statistic), fallback: "m³"),
            waterUnit: data.unit(of: preferences.waterSources.map(\.statistic), fallback: "L")
        )
    }
}
#endif
