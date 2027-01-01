import HADashboardUIKit
import SwiftUI

/// One card of the energy dashboard, drawn from what the runtime works out of the statistics:
/// the frontend's energy cards, card by card.
struct DashboardEnergyCardView: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    /// What the legends and the devices chart hide, and how the devices chart is drawn.
    @State private var hidden: Set<String> = []
    @State private var devicesMode = HAEnergyDevicesChartMode.bar

    let card: EnergyCard
    let preferences: EnergyDashboardPreferences
    let data: DashboardEnergyData
    let range: EnergyDateRange
    let period: EnergyStatisticsPeriod
    /// The dashboard's combine-sources flag, which a card without its own follows.
    let combineFlag: Bool?
    let isComparing: Bool
    let currency: String?
    /// The title a dashboard's configuration gives the card, over the energy dashboard's own.
    var titleOverride: String?
    /// How a dashboard's configuration puts the devices of a flow diagram together, over the card's own.
    var groupingOverride: EnergySankeyGrouping?

    private var labels: DashboardEnergyLabels {
        DashboardEnergyLabels(context: context, metadata: data.metadata, strings: strings)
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
        case let .energySankey(isGrouped):
            sankey(
                .energy(preferences: preferences, changes: data.changes, grouping: grouping(isGrouped)),
                unit: "kWh"
            )
        case let .gasSankey(isGrouped):
            sankey(
                .resource(.gas, preferences: preferences, changes: data.changes, grouping: grouping(isGrouped)),
                unit: gasUnit
            )
        case let .waterSankey(isGrouped):
            sankey(
                .resource(.water, preferences: preferences, changes: data.changes, grouping: grouping(isGrouped)),
                unit: waterUnit
            )
        case let .powerSourcesGraph(_, showsLegend):
            DashboardEnergyPowerGraphCard(
                states: context.states,
                title: title,
                preferences: preferences,
                range: range,
                showsLegend: showsLegend,
                noDataText: noDataText
            )
        case let .powerSankey(isGrouped):
            liveSankey(.power, isGrouped: isGrouped)
        case let .waterFlowSankey(isGrouped):
            liveSankey(.water, isGrouped: isGrouped)
        case let .gasFlowSankey(isGrouped):
            liveSankey(.gas, isGrouped: isGrouped)
        case .setupWizard:
            // Not drawn natively yet.
            EmptyView()
        }
    }

    private var title: String {
        titleOverride ?? card.title?.text(strings) ?? ""
    }

    // MARK: - Flow diagrams

    private func grouping(_ isGrouped: Bool) -> EnergySankeyGrouping {
        groupingOverride ?? EnergySankeyGrouping(byFloor: isGrouped, byArea: isGrouped, hass: context.hass)
    }

    private func sankey(_ sankey: EnergySankey, unit: String) -> some View {
        DashboardEnergySankeyCard(
            title: title,
            sankey: sankey,
            noDataText: noDataText,
            labels: labels,
            figure: { amount($0, unit: unit) }
        )
    }

    private func liveSankey(_ flow: DashboardEnergyLiveSankeyCard.Flow, isGrouped: Bool) -> some View {
        DashboardEnergyLiveSankeyCard(
            states: context.states,
            flow: flow,
            title: title,
            preferences: preferences,
            grouping: grouping(isGrouped),
            labels: labels
        )
    }

    // MARK: - Formatting

    private var figures: DashboardEnergyFigures {
        DashboardEnergyFigures(presenter: presenter)
    }

    private func amount(_ value: Double, unit: String) -> String {
        figures.amount(value, unit: unit)
    }

    private func consumption(_ value: Double?, unit: String = "kWh", target: String? = nil) -> String {
        figures.consumption(value, unit: unit, target: target)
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
        // The server's day: the range starts at its midnight, not at the device's.
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar.isDateInToday(range.start)
    }

    private var noDataText: String {
        startsToday ? strings.energyGraphNoData : strings.energyGraphNoDataPeriod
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
        return HAAlertView(strings.energyCompareInfo(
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
        return HAEnergyDistributionCard(
            title: titleOverride ?? strings.energyDistribution,
            labels: HAEnergyDistributionLabels(
                lowCarbon: strings.energyPhraseLowCarbon,
                solar: strings.energySolar,
                gas: strings.energyGas,
                water: strings.energyWater,
                grid: strings.energyGrid,
                battery: strings.energyBattery,
                home: strings.energyHome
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
        let imported = amount(balance.imported, unit: "kWh")
        let exported = amount(balance.exported, unit: "kWh")
        let net = amount(abs(balance.net), unit: "kWh")
        return HAEnergyGridBalance(
            title: titleOverride ?? strings.energyCardGridBalance,
            imported: balance.imported,
            exported: balance.exported,
            importedText: imported,
            exportedText: exported,
            netText: (balance.net < 0 ? "-" : "") + net,
            importedTooltip: strings.energyBalanceImported(imported),
            exportedTooltip: strings.energyBalanceExported(exported),
            netTooltip: balance.isNetImport ? strings.energyBalanceNetImport(net) : strings.energyBalanceNetExport(net)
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
        let info = gauge.tooltip.map { $0.text(strings) }.joined(separator: "\n\n")
        if gauge.isHidden {
            EmptyView()
        } else if let value = gauge.value {
            if kind == .gridNeutrality {
                HAEnergyGaugeCard(
                    value: value,
                    valueText: amount(abs(gauge.netEnergy ?? 0), unit: "kWh"),
                    name: gauge.text?.text(strings) ?? "",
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
                    name: gauge.text?.text(strings) ?? "",
                    info: info,
                    color: color(of: gauge.severity)
                )
            }
        } else {
            HAEnergyGaugeCard(fallback: gauge.text?.text(strings) ?? "")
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
        return HAEnergySourcesTable(
            title: titleOverride ?? strings.energyTotals,
            columns: HAEnergySourcesTableColumns(
                source: strings.energyTableSource,
                energy: strings.energyTableEnergy,
                cost: table.showsCosts ? strings.energyTableCost : nil,
                previousEnergy: table.showsCompare ? strings.energyTablePreviousEnergy : nil,
                previousCost: table.showsCompare && table.showsCosts ? strings.energyTablePreviousCost : nil
            ),
            rows: table.rows.enumerated().map { index, row in
                HAEnergySourcesTableRow(
                    id: "\(index)",
                    label: labels.text(row.label),
                    // No index is no bullet: a total row, outside the Summary's totals only.
                    color: row.colorIndex.flatMap { index in row.category.map { DashboardEnergyColors.color(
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
                color: DashboardEnergyColors.color(line.kind, index: line.colorIndex),
                points: line.points,
                isNegative: line.kind.isNegative
            )
        }
        let isEmpty = series.allSatisfy(\.points.isEmpty)
        return HAEnergyGraphCard(title: titleOverride ?? strings.energyUsage, noDataText: isEmpty ? noDataText : nil) {
            HStack(spacing: DesignSystem.Spaces.one) {
                if let total = graph.totalConsumption, total > 0 {
                    HAEnergyGraphChip(
                        amount(total, unit: "kWh"),
                        tooltip: strings.energyGraphTotal(amount(total, unit: "kWh"))
                    )
                }
                if let cost = graph.netCost, currency != nil {
                    HAEnergyGraphChip(money(cost), tooltip: strings.energyGraphNetCost(money(cost)))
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
        case .solar: (strings.energyCardSolarProduction, "kWh", FrontendColors.energySolarColor.color)
        case .gas: (strings.energyCardGasConsumption, gasUnit, FrontendColors.energyGasColor.color)
        default: (strings.energyCardWaterConsumption, waterUnit, FrontendColors.energyWaterColor.color)
        }
        let combined = (combine ?? combineFlag ?? false) && sources.count > 1
        let category: EnergySourcesTableCategory = kind == .solar ? .solar : kind == .gas ? .gas : .water
        var series: [Series] = sources.enumerated().map { index, source in
            let name = source.name ?? labels.text(.statistic(source.statistic))
            return Series(
                id: source.statistic,
                name: kind == .solar ? strings.energyGraphProduction(name) : name,
                color: DashboardEnergyColors.color(category, index: index),
                points: (data.changes.byStatistic[source.statistic] ?? []).map { EnergyChartPoint(
                    start: $0.start,
                    value: $0.value
                ) },
                isNegative: false
            )
        }
        if combined {
            let byStart = data.changes.byStart(sources.map(\.statistic))
            let name = kind == .solar ? strings.energySolar : kind == .gas ? strings.energyGas
                : strings.energyWater
            series = [Series(
                id: kind.rawValue,
                name: kind == .solar ? strings.energyGraphProduction(name) : name,
                color: color,
                points: byStart.keys.sorted().map { EnergyChartPoint(start: $0, value: byStart[$0] ?? 0) },
                isNegative: false
            )]
        }
        let total = data.changes.total(sources.map(\.statistic))
        return HAEnergyGraphCard(
            title: titleOverride ?? title,
            noDataText: series.allSatisfy(\.points.isEmpty) ? noDataText : nil
        ) {
            if total > 0 {
                HAEnergyGraphChip(
                    amount(total, unit: unit),
                    tooltip: kind == .solar ? strings.energyGraphTotalProduced(amount(total, unit: unit))
                        : strings.energyGraphTotal(amount(total, unit: unit))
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
                color: DashboardEnergyColors.palette(device.paletteIndex),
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
        return HAEnergyGraphCard(title: titleOverride ?? strings.energyCardDevicesDetail) {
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
            title: titleOverride ?? strings.energyDevices,
            items: totals.entries.map { entry in
                HAEnergyDevicesChartItem(
                    id: entry.statistic ?? labels.text(entry.label),
                    name: labels.text(entry.label),
                    value: entry.value,
                    valueText: amount(entry.value, unit: "kWh"),
                    compareValue: entry.compareValue,
                    color: DashboardEnergyColors.palette(entry.paletteIndex),
                    isTappable: entry.statistic.flatMap(context.states.entity) != nil
                )
            },
            unit: "kWh",
            totalLabel: strings.energyTotal,
            totalText: { amount($0, unit: "kWh") },
            changeChartTypeLabel: strings.energyGraphChangeChartType,
            mode: $devicesMode,
            hidden: $hidden,
            onDevice: { item in context.run(.moreInfo(entityId: item.id)) }
        )
    }
}
