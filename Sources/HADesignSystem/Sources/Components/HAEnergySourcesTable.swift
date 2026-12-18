#if !os(watchOS)
import SwiftUI

/// Every meter feeding the energy dashboard with what it measured, drawn as the frontend's
/// `hui-energy-sources-table-card`: a data table running the card's full width, a 56pt header row
/// ("Source", "Energy", "Cost"), 52pt rows split by hairlines, a 32×16 swatch per meter (its colour
/// as the border, half of it as the fill), and total rows in medium weight under a divider of their
/// own.
///
/// Rows arrive in the order and with the wording the frontend builds them in — solar, battery,
/// grid, gas, water, then the total of costs — because which rows exist depends on the dashboard's
/// preferences, which are the app's business.
public struct HAEnergySourcesTable: View {
    private let title: String?
    private let columns: HAEnergySourcesTableColumns?
    private let rows: [HAEnergySourcesTableRow]

    /// - Parameters:
    ///   - columns: The header row; `nil` draws none. The cost column is shown when the header
    ///     names it, or without a header when any row has a cost.
    ///   - rows: The table's rows, top to bottom.
    public init(title: String? = nil, columns: HAEnergySourcesTableColumns?, rows: [HAEnergySourcesTableRow]) {
        self.title = title
        self.columns = columns
        self.rows = rows
    }

    /// Groups of meters, each closed by its total, and a grand total under them.
    ///
    /// - Parameter showsOnlyTotals: Collapses each group to its total, the frontend's
    ///   `show_only_totals` — for a dashboard that wants the shape of the month, not every meter.
    public init(
        title: String? = nil,
        groups: [HAEnergySourceGroup],
        totalEnergy: String,
        totalCost: String? = nil,
        showsOnlyTotals: Bool = false
    ) {
        var rows: [HAEnergySourcesTableRow] = []
        for group in groups {
            if !showsOnlyTotals {
                rows += group.rows.map {
                    HAEnergySourcesTableRow(
                        id: $0.id,
                        label: $0.name,
                        color: $0.color,
                        energy: $0.energy,
                        cost: $0.cost
                    )
                }
            }
            rows.append(HAEnergySourcesTableRow(
                id: "\(group.id)-total",
                label: group.title,
                color: showsOnlyTotals ? group.rows.first?.color : nil,
                energy: group.totalEnergy,
                cost: group.totalCost,
                isTotal: !showsOnlyTotals
            ))
        }
        rows.append(HAEnergySourcesTableRow(
            id: "total",
            label: "Total",
            energy: totalEnergy,
            cost: totalCost,
            isTotal: true
        ))
        self.init(title: title, columns: nil, rows: rows)
    }

    private var showsCost: Bool {
        if let columns {
            return columns.cost != nil
        }
        return rows.contains { $0.cost != nil || $0.compareCost != nil }
    }

    private var divider: Color { Color.haDivider }

    public var body: some View {
        HACard(header: title) {
            Grid(alignment: .leading, horizontalSpacing: .zero, verticalSpacing: .zero) {
                if let columns {
                    GridRow {
                        Color.clear
                            .frame(width: 48, height: 1)
                        Text(columns.source)
                            .lineLimit(1)
                            .padding(.horizontal, DesignSystem.Spaces.two)
                            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        VStack(alignment: .trailing, spacing: .zero) {
                            Text(columns.energy)
                            if let previous = columns.previousEnergy {
                                Text(previous)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                                    .multilineTextAlignment(.trailing)
                            }
                        }
                        .padding(.horizontal, DesignSystem.Spaces.two)
                        .gridColumnAlignment(.trailing)
                        if showsCost {
                            VStack(alignment: .trailing, spacing: .zero) {
                                Text(columns.cost ?? "")
                                if let previous = columns.previousCost {
                                    Text(previous)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                                        .multilineTextAlignment(.trailing)
                                }
                            }
                            .padding(.horizontal, DesignSystem.Spaces.two)
                            .gridColumnAlignment(.trailing)
                        }
                    }
                    .font(.system(size: 14, weight: .medium))
                    .tracking(0.1)
                    .foregroundStyle(Color(uiColor: .label))
                }

                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    // A row's bottom border, doubled by a total row's own top border.
                    if index > 0 || columns != nil {
                        divider
                            .frame(height: row.isTotal ? 2 : 1)
                            .gridCellUnsizedAxes(.horizontal)
                    }
                    GridRow {
                        Group {
                            if let color = row.color {
                                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half)
                                    .fill(color.opacity(0.5))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half)
                                            .strokeBorder(color, lineWidth: 1)
                                    }
                                    .frame(width: 32, height: 16)
                            } else {
                                Color.clear.frame(width: 32, height: 16)
                            }
                        }
                        .padding(.leading, DesignSystem.Spaces.two)
                        .frame(width: 48, alignment: .leading)
                        Text(row.label)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.horizontal, DesignSystem.Spaces.two)
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        VStack(alignment: .trailing, spacing: .zero) {
                            Text(row.energy ?? "")
                            if let compare = row.compareEnergy {
                                Text(compare)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                            }
                        }
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, DesignSystem.Spaces.two)
                        .gridColumnAlignment(.trailing)
                        if showsCost {
                            VStack(alignment: .trailing, spacing: .zero) {
                                Text(row.cost ?? "")
                                if let compare = row.compareCost {
                                    Text(compare)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                                }
                            }
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, DesignSystem.Spaces.two)
                            .gridColumnAlignment(.trailing)
                        }
                    }
                    .font(.system(size: 14, weight: row.isTotal ? .medium : .regular))
                    .tracking(0.25)
                    .foregroundStyle(Color(uiColor: .label))
                    .contentShape(Rectangle())
                    .modify { view in
                        if let onTap = row.onTap {
                            view.onTapGesture(perform: onTap)
                        } else {
                            view
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .environment(\.layoutDirection, .leftToRight)
            .textSelection(.enabled)
        }
    }
}

private let sampleColumns = HAEnergySourcesTableColumns(source: "Source", energy: "Energy", cost: "Cost")

#Preview("Totals only") {
    HAEnergySourcesTable(
        title: "Totals",
        columns: sampleColumns,
        rows: [
            .init(id: "solar", label: "Solar total", color: FrontendColors.energySolarColor.color, energy: "0 kWh"),
            .init(
                id: "battery",
                label: "Battery total",
                color: FrontendColors.energyBatteryOutColor.color,
                energy: "0.12 kWh"
            ),
            .init(
                id: "grid",
                label: "Grid total",
                color: FrontendColors.energyGridConsumptionColor.color,
                energy: "2.7 kWh"
            ),
            .init(id: "gas", label: "Gas total", color: FrontendColors.energyGasColor.color, energy: "0.02 m³"),
            .init(id: "water", label: "Water total", color: FrontendColors.energyWaterColor.color, energy: "1.8 L"),
        ]
    )
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

#Preview("Electricity, comparing") {
    HAEnergySourcesTable(
        title: "Totals",
        columns: .init(
            source: "Source",
            energy: "Energy",
            cost: "Cost",
            previousEnergy: "Previous energy",
            previousCost: "Previous cost"
        ),
        rows: [
            .init(
                id: "solar",
                label: "Agent solar",
                color: FrontendColors.energySolarColor.color,
                energy: "0 kWh",
                compareEnergy: "1.2 kWh"
            ),
            .init(id: "solar-total", label: "Solar total", energy: "0 kWh", compareEnergy: "1.2 kWh", isTotal: true),
            .init(
                id: "import",
                label: "Agent grid import",
                color: FrontendColors.energyGridConsumptionColor.color,
                energy: "2.7 kWh",
                compareEnergy: "3.1 kWh",
                cost: "€0.00",
                compareCost: "€0.81"
            ),
            .init(
                id: "export",
                label: "Agent grid export",
                color: FrontendColors.energyGridReturnColor.color,
                energy: "-0 kWh",
                compareEnergy: "-0.4 kWh",
                cost: "-€0.00",
                compareCost: "-€0.02"
            ),
            .init(
                id: "grid-total",
                label: "Grid total",
                energy: "2.7 kWh",
                compareEnergy: "2.7 kWh",
                cost: "€0.00",
                compareCost: "€0.79",
                isTotal: true
            ),
        ]
    )
    .padding(DesignSystem.Spaces.one)
    .background(Color.haNeutralQuietFill)
}

extension HAEnergySourcesTable: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-sources-table-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
