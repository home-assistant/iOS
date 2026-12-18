import HADashboardUI
import Shared
import SwiftUI

/// One card of the energy dashboard, drawn from what the runtime works out of the statistics:
/// the frontend's energy cards, card by card.
struct NativeEnergyCardView: View {
    @EnvironmentObject private var context: DashboardContext
    /// What the legends and the devices chart hide, and how the devices chart is drawn.
    @State private var hidden: Set<String> = []
    @State private var devicesMode = HAEnergyDevicesChartMode.bar

    let card: EnergyCard
    let preferences: EnergyDashboardPreferences
    let data: NativeEnergyData
    let range: EnergyDateRange
    let period: EnergyStatisticsPeriod
    /// The dashboard's combine-sources flag, which a card without its own follows.
    let combineFlag: Bool?
    let isComparing: Bool
    let currency: String?

    private var labels: NativeEnergyLabels {
        NativeEnergyLabels(context: context, metadata: data.metadata)
    }

    private var presenter: DashboardEntityPresenter {
        context.presenter
    }

    var body: some View {
        switch card {
        case .compare:
            if isComparing {
                compareBanner
            }
        case .distribution:
            distribution
        case .gridBalance:
            gridBalance
        case let .gauge(kind):
            gauge(kind)
        case let .gaugeGrid(kinds, columns):
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: DesignSystem.Spaces.one),
                    count: max(columns, 1)
                ),
                spacing: DesignSystem.Spaces.one
            ) {
                ForEach(kinds, id: \.self) { kind in
                    gauge(kind)
                }
            }
        case let .sourcesTable(types, onlyTotals, combine):
            sourcesTable(types: types, onlyTotals: onlyTotals, combine: combine)
        case let .usageGraph(combine):
            usageGraph(combine: combine)
        case let .solarGraph(combine):
            resourceGraph(.solar, combine: combine)
        case let .gasGraph(combine):
            resourceGraph(.gas, combine: combine)
        case let .waterGraph(combine):
            resourceGraph(.water, combine: combine)
        case .devicesDetailGraph:
            devicesDetail
        case .devicesGraph:
            devices
        case .energySankey, .gasSankey, .waterSankey, .powerSourcesGraph, .powerSankey, .waterFlowSankey,
             .gasFlowSankey, .setupWizard:
            // Not drawn natively yet.
            EmptyView()
        }
    }

    // MARK: - Formatting

    private func number(_ value: Double, fractionDigits: ClosedRange<Int>) -> String {
        let formatter = NumberFormatter()
        formatter.locale = presenter.language
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = fractionDigits.lowerBound
        formatter.maximumFractionDigits = fractionDigits.upperBound
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    /// An amount as the frontend writes the cards' totals: at most two decimals, with its unit.
    private func amount(_ value: Double, unit: String) -> String {
        "\(number(value, fractionDigits: 0 ... 2)) \(unit)"
    }

    /// `formatConsumptionShort`: scaled among Wh … TWh, or into a unit shared with others.
    private func consumption(_ value: Double?, unit: String = "kWh", target: String? = nil) -> String {
        let quantity = EnergyQuantity.consumption(value, unit: unit, targetUnit: target)
        return "\(number(quantity.value, fractionDigits: quantity.minimumFractionDigits ... quantity.maximumFractionDigits)) \(quantity.unit)"
    }

    private func money(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = presenter.language
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    private var gasUnit: String {
        preferences.gasSources.first.flatMap { data.metadata[$0.statistic]?.unit } ?? "m³"
    }

    private var waterUnit: String {
        preferences.waterSources.first.flatMap { data.metadata[$0.statistic]?.unit } ?? "L"
    }

    private var startsToday: Bool {
        Calendar.current.isDateInToday(range.start)
    }

    private var noDataText: String {
        startsToday ? L10n.NativeHome.Energy.Graph.noData : L10n.NativeHome.Energy.Graph.noDataPeriod
    }

    private var calendarUnit: Calendar.Component {
        switch period {
        case .fiveMinutes: .minute
        case .hour: .hour
        case .day: .day
        case .month: .month
        }
    }

    private func axisLabel(_ date: Date) -> String {
        presenter.axisText(date, spanning: range.end.timeIntervalSince(range.start))
    }

    // MARK: - Compare

    private var compareBanner: some View {
        let compare = range.compareRange(.previous, calendar: calendar)
        return HAAlertView(L10n.NativeHome.Energy.Compare.info(
            presenter.dateText(range.start),
            presenter.dateText(compare.start)
        ))
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar
    }

    // MARK: - Distribution

    private var distribution: some View {
        let values = EnergyDistributionValues(
            preferences: preferences,
            changes: data.changes,
            includesNow: range.end >= Date(),
            entityReading: { entityId in
                context.states.entity(entityId).flatMap { entity in
                    Double(entity.state).map { ($0, entity.attributes.dictionary["unit_of_measurement"] as? String) }
                }
            }
        )
        let unit = values.sharedUnit
        let names = L10n.NativeHome.Energy.self
        return HAEnergyDistributionCard(
            title: names.distribution,
            labels: HAEnergyDistributionLabels(
                lowCarbon: L10n.NativeHome.Energy.Phrase.lowCarbon,
                solar: names.solar,
                gas: names.gas,
                water: names.water,
                grid: names.grid,
                battery: names.battery,
                home: names.home
            ),
            home: consumption(values.homeConsumption, target: unit),
            homeRing: HAEnergyDistributionHomeRing(
                solar: values.homeArcs.solar,
                battery: values.homeArcs.battery,
                lowCarbon: values.homeArcs.lowCarbon,
                grid: values.homeArcs.grid
            ),
            grid: values.hasGrid ? HAEnergyDistributionGrid(
                imported: consumption(values.fromGrid, target: unit),
                returned: values.hasReturn ? consumption(values.returnedToGrid, target: unit) : nil
            ) : nil,
            solar: values.hasSolar ? consumption(values.solarProduction, target: unit) : nil,
            battery: values.hasBattery ? HAEnergyDistributionBattery(
                charged: consumption(values.batteryIn, target: unit),
                discharged: consumption(values.batteryOut, target: unit),
                stateOfCharge: values.batteryStateOfCharge.map { "\(Int($0.rounded())) %" }
            ) : nil,
            gas: values.hasGas ? consumption(values.gasUsage, unit: gasUnit) : nil,
            water: values.hasWater ? consumption(values.waterUsage, unit: waterUnit) : nil,
            lowCarbon: values.lowCarbonEnergy.map { consumption($0, target: unit) },
            flows: HAEnergyDistributionFlows(
                gridToHome: values.gridConsumption,
                homeToGrid: values.homeToGrid,
                solarToHome: values.solarConsumption ?? 0,
                solarToGrid: values.solarToGrid ?? 0,
                solarToBattery: values.solarToBattery ?? 0,
                batteryToHome: values.batteryConsumption ?? 0,
                gridToBattery: values.gridToBattery ?? 0,
                batteryToGrid: values.batteryToGrid ?? 0,
                gas: values.gasUsage ?? 0,
                water: values.waterUsage ?? 0
            )
        )
    }

    // MARK: - Grid balance and gauges

    private var gridBalance: some View {
        let balance = EnergyGridBalance(preferences: preferences, changes: data.changes)
        let text = L10n.NativeHome.Energy.Balance.self
        let imported = amount(balance.imported, unit: "kWh")
        let exported = amount(balance.exported, unit: "kWh")
        let net = amount(abs(balance.net), unit: "kWh")
        return HAEnergyGridBalance(
            title: L10n.NativeHome.Energy.Card.gridBalance,
            imported: balance.imported,
            exported: balance.exported,
            importedText: imported,
            exportedText: exported,
            netText: (balance.net < 0 ? "-" : "") + net,
            importedTooltip: text.imported(imported),
            exportedTooltip: text.exported(exported),
            netTooltip: balance.isNetImport ? text.netImport(net) : text.netExport(net)
        )
    }

    /// Whether the server has the carbon signal the low-carbon gauge reads.
    private var carbonSignal: EnergyCarbonSignal {
        guard let entry = context.hass.entities.values.first(where: { $0.platform == "co2signal" }) else {
            return .none
        }
        return context.states.entity(entry.entityId) == nil ? .withoutState : .available
    }

    @ViewBuilder
    private func gauge(_ kind: EnergyGaugeKind) -> some View {
        let gauge = EnergyGauge(kind, preferences: preferences, changes: data.changes, carbonSignal: carbonSignal)
        let info = gauge.tooltip.map(\.text).joined(separator: "\n\n")
        if gauge.isHidden {
            EmptyView()
        } else if let value = gauge.value {
            if kind == .gridNeutrality {
                HAEnergyGaugeCard(
                    value: value,
                    valueText: amount(abs(gauge.netEnergy ?? 0), unit: "kWh"),
                    name: gauge.text?.text ?? "",
                    info: info,
                    levels: [
                        HAGaugeLevel(level: -1, color: FrontendColors.energyGridReturnColor.color),
                        HAGaugeLevel(level: 0, color: FrontendColors.energyGridConsumptionColor.color),
                    ]
                )
            } else {
                HAEnergyGaugeCard(
                    value: value,
                    valueText: "\(Int(value.rounded())) %",
                    name: gauge.text?.text ?? "",
                    info: info,
                    color: color(of: gauge.severity)
                )
            }
        } else {
            HAEnergyGaugeCard(fallback: gauge.text?.text ?? "")
        }
    }

    private func color(of severity: EnergyGaugeSeverity?) -> Color {
        switch severity {
        case .green: FrontendColors.successColor.color
        case .yellow: FrontendColors.warningColor.color
        case .red: FrontendColors.errorColor.color
        case .normal, nil: FrontendColors.infoColor.color
        }
    }

    // MARK: - Totals

    private func sourcesTable(types: [EnergySourceKind]?, onlyTotals: Bool, combine: Bool?) -> some View {
        let table = EnergySourcesTable(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            info: data.info,
            types: types,
            onlyTotals: onlyTotals,
            combine: combine ?? combineFlag ?? false,
            gasUnit: gasUnit,
            waterUnit: waterUnit
        )
        let names = L10n.NativeHome.Energy.Table.self
        return HAEnergySourcesTable(
            title: L10n.NativeHome.Energy.totals,
            columns: HAEnergySourcesTableColumns(
                source: names.source,
                energy: names.energy,
                cost: table.showsCosts ? names.cost : nil,
                previousEnergy: table.showsCompare ? names.previousEnergy : nil,
                previousCost: table.showsCompare && table.showsCosts ? names.previousCost : nil
            ),
            rows: table.rows.enumerated().map { index, row in
                HAEnergySourcesTableRow(
                    id: "\(index)",
                    label: labels.text(row.label),
                    // No index is no bullet: a total row, outside the Summary's totals only.
                    color: row.colorIndex.flatMap { index in row.category.map { NativeEnergyColors.color(
                        $0,
                        index: index
                    ) } },
                    energy: row.energy.map { amount($0, unit: row.unit) },
                    compareEnergy: row.compareEnergy.map { amount($0, unit: row.unit) },
                    cost: row.cost.map(money),
                    compareCost: row.compareCost.map(money),
                    isTotal: row.isTotal,
                    onTap: row.moreInfoEntity.map { entityId in { context.run(.moreInfo(entityId: entityId)) } }
                )
            }
        )
    }

    // MARK: - Graphs

    private struct Series {
        let id: String
        let name: String
        let color: Color
        let points: [EnergyChartPoint]
        let isNegative: Bool
    }

    /// A stacked bar chart of series, with the toggle legend under it.
    private func chart(_ series: [Series], unit: String, legendValues: [String: String] = [:]) -> some View {
        let visible = series.filter { !hidden.contains($0.id) }
        var byStart: [Date: [HAStatisticsBar.Contribution]] = [:]
        for line in visible {
            for point in line.points where point.value != 0 {
                let value = line.isNegative ? -abs(point.value) : point.value
                byStart[point.start, default: []].append(.init(name: line.name, value: value))
            }
        }
        let bars = byStart.keys.sorted().map { HAStatisticsBar(date: $0, contributions: byStart[$0] ?? []) }
        return VStack(spacing: DesignSystem.Spaces.one) {
            HAStatisticsChart(
                bars: bars,
                colors: Dictionary(series.map { ($0.name, $0.color) }, uniquingKeysWith: { first, _ in first }),
                height: 200,
                timeZone: presenter.timeZone,
                unit: calendarUnit,
                domain: range.start ... max(range.end, range.start),
                axisLabel: axisLabel,
                valueUnit: unit,
                isOutlined: true,
                showsLegend: false
            )
            let items = series.filter { $0.points.contains { $0.value != 0 } }.map {
                HAEnergyChartLegendItem(id: $0.id, name: $0.name, color: $0.color, value: legendValues[$0.id])
            }
            // One series needs no legend, as in the frontend's charts.
            if items.count > 1 {
                HAEnergyChartLegend(items: items, hidden: $hidden)
            }
        }
    }

    private func usageGraph(combine: Bool?) -> some View {
        let graph = EnergyUsageGraph(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            info: data.info,
            combine: combine ?? combineFlag ?? false
        )
        let series = graph.series.map { line in
            Series(
                id: line.id,
                name: labels.text(line.label),
                color: NativeEnergyColors.color(line.kind, index: line.colorIndex),
                points: line.points,
                isNegative: line.kind.isNegative
            )
        }
        let isEmpty = series.allSatisfy(\.points.isEmpty)
        return HAEnergyGraphCard(title: L10n.NativeHome.Energy.usage, noDataText: isEmpty ? noDataText : nil) {
            HStack(spacing: DesignSystem.Spaces.one) {
                if let total = graph.totalConsumption, total > 0 {
                    HAEnergyGraphChip(
                        amount(total, unit: "kWh"),
                        tooltip: L10n.NativeHome.Energy.Graph.total(amount(total, unit: "kWh"))
                    )
                }
                if let cost = graph.netCost, currency != nil {
                    HAEnergyGraphChip(money(cost), tooltip: L10n.NativeHome.Energy.Graph.netCost(money(cost)))
                }
            }
        } content: {
            chart(series, unit: "kWh")
        }
    }

    /// The solar, gas or water graph: a bar per source and period, the sources stacked.
    private func resourceGraph(_ kind: EnergySourceKind, combine: Bool?) -> some View {
        let sources: [(statistic: String, name: String?)] = switch kind {
        case .solar: preferences.solarSources.map { ($0.statistic, $0.name) }
        case .gas: preferences.gasSources.map { ($0.statistic, $0.name) }
        case .water: preferences.waterSources.map { ($0.statistic, $0.name) }
        default: []
        }
        let (title, unit, color): (String, String, Color) = switch kind {
        case .solar: (L10n.NativeHome.Energy.Card.solarProduction, "kWh", FrontendColors.energySolarColor.color)
        case .gas: (L10n.NativeHome.Energy.Card.gasConsumption, gasUnit, FrontendColors.energyGasColor.color)
        default: (L10n.NativeHome.Energy.Card.waterConsumption, waterUnit, FrontendColors.energyWaterColor.color)
        }
        let combined = (combine ?? combineFlag ?? false) && sources.count > 1
        let category: EnergySourcesTableCategory = kind == .solar ? .solar : kind == .gas ? .gas : .water
        var series: [Series] = sources.enumerated().map { index, source in
            let name = source.name ?? labels.text(.statistic(source.statistic))
            return Series(
                id: source.statistic,
                name: kind == .solar ? L10n.NativeHome.Energy.Graph.production(name) : name,
                color: NativeEnergyColors.color(category, index: index),
                points: (data.changes.byStatistic[source.statistic] ?? []).map { EnergyChartPoint(
                    start: $0.start,
                    value: $0.value
                ) },
                isNegative: false
            )
        }
        if combined {
            let byStart = data.changes.byStart(sources.map(\.statistic))
            let name = kind == .solar ? L10n.NativeHome.Energy.solar : kind == .gas ? L10n.NativeHome.Energy.gas
                : L10n.NativeHome.Energy.water
            series = [Series(
                id: kind.rawValue,
                name: kind == .solar ? L10n.NativeHome.Energy.Graph.production(name) : name,
                color: color,
                points: byStart.keys.sorted().map { EnergyChartPoint(start: $0, value: byStart[$0] ?? 0) },
                isNegative: false
            )]
        }
        let total = data.changes.total(sources.map(\.statistic))
        return HAEnergyGraphCard(title: title, noDataText: series.allSatisfy(\.points.isEmpty) ? noDataText : nil) {
            if total > 0 {
                HAEnergyGraphChip(
                    amount(total, unit: unit),
                    tooltip: kind == .solar ? L10n.NativeHome.Energy.Graph.totalProduced(amount(total, unit: unit))
                        : L10n.NativeHome.Energy.Graph.total(amount(total, unit: unit))
                )
            }
        } content: {
            chart(series, unit: unit)
        }
    }

    // MARK: - Devices

    private var devicesDetail: some View {
        let detail = EnergyDevicesDetail(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges
        )
        var series = detail.devices.map { device in
            Series(
                id: device.statistic ?? labels.text(device.label),
                name: labels.text(device.label),
                color: NativeEnergyColors.palette(device.paletteIndex),
                points: device.points,
                isNegative: false
            )
        }
        for extra in [detail.untracked, detail.overReported].compactMap({ $0 }) {
            series.append(Series(
                id: labels.text(extra.label),
                name: labels.text(extra.label),
                color: FrontendColors.historyUnknownColor.color,
                points: extra.points,
                isNegative: false
            ))
        }
        let values = Dictionary(uniqueKeysWithValues: series.map { line in
            (line.id, amount(line.points.reduce(0) { $0 + $1.value }, unit: "kWh"))
        })
        return HAEnergyGraphCard(title: L10n.NativeHome.Energy.Card.devicesDetail) {
            chart(series, unit: "kWh", legendValues: values)
        }
    }

    private var devices: some View {
        let totals = EnergyDevicesTotals(
            preferences: preferences,
            changes: data.changes,
            compareChanges: data.compareChanges,
            includesUntracked: preferences.hasEnergySource
        )
        return HAEnergyDevicesChart(
            title: L10n.NativeHome.Energy.devices,
            items: totals.entries.map { entry in
                HAEnergyDevicesChartItem(
                    id: entry.statistic ?? labels.text(entry.label),
                    name: labels.text(entry.label),
                    value: entry.value,
                    valueText: amount(entry.value, unit: "kWh"),
                    compareValue: entry.compareValue,
                    color: NativeEnergyColors.palette(entry.paletteIndex),
                    isTappable: entry.statistic.flatMap(context.states.entity) != nil
                )
            },
            unit: "kWh",
            totalLabel: L10n.NativeHome.Energy.total,
            totalText: { amount($0, unit: "kWh") },
            changeChartTypeLabel: L10n.NativeHome.Energy.Graph.changeChartType,
            mode: $devicesMode,
            hidden: $hidden,
            onDevice: { item in context.run(.moreInfo(entityId: item.id)) }
        )
    }
}
