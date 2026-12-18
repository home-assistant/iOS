import HADashboardUI
import Shared
import SwiftUI

/// The energy dashboard, drawn by the app: where the home's energy came from and went over a day,
/// a week, a month or a year. The app's side of the frontend's energy panel, made of the cards its
/// electricity view has: the period, the distribution, the usage graph, the totals and the
/// devices.
///
/// A home with nothing set up gets the frontend's setup wizard there, which has no native version
/// yet: it is said.
struct NativeEnergyPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @State private var period: EnergyPeriod = .day
    /// A moment in the stretch shown; the stretch is the period that holds it.
    @State private var anchor = Date()
    @State private var changes: EnergyChanges?
    @State private var metadata: [String: (name: String?, unit: String?)] = [:]
    @State private var hasFailed = false
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    private let title: String
    private let barItems: BarItems

    /// The frontend's chart colours, one device after the other.
    private static var deviceColors: [FrontendColors] {
        [.color1, .color2, .color3, .color4, .color5, .color6, .color7, .color8, .color9, .color10]
    }

    init(viewModel: NativeHomeViewModel, title: String, @ToolbarContentBuilder barItems: () -> BarItems) {
        self.viewModel = viewModel
        self.title = title
        self.barItems = barItems()
    }

    private var presenter: DashboardEntityPresenter {
        viewModel.context.presenter
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = presenter.timeZone
        return calendar
    }

    private var interval: DateInterval {
        period.interval(containing: anchor, calendar: calendar)
    }

    var body: some View {
        let preferences = viewModel.energyPreferences
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.two) {
                    if preferences.isEmpty {
                        HAEmptyStateView(icon: .lightningBoltIcon, description: L10n.NativeHome.Energy.notSetUp)
                    } else {
                        periodSelector
                        if let changes {
                            cards(preferences: preferences, changes: changes)
                        } else if hasFailed {
                            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: L10n.NativeHome.Energy.failed)
                        } else {
                            ProgressView()
                                .padding(DesignSystem.Spaces.four)
                        }
                    }
                }
                .padding(DesignSystem.Spaces.two)
            }
            .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
            .refreshable {
                await load(preferences: preferences)
            }
            .navigationTitle(title)
            .nativeHomeBarStyle()
            .toolbar {
                barItems
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: nil,
                    onEdit: {},
                    notificationsSourceID: notificationsSourceID
                )
            }
        }
        .task(id: "\(period.rawValue)|\(interval.start.timeIntervalSince1970)|\(preferences.allStatistics)") {
            await load(preferences: preferences)
        }
    }

    // MARK: - Cards

    private var periodSelector: some View {
        HAEnergyPeriodSelector(
            label: intervalText,
            periods: EnergyPeriod.allCases.map { HAToggleButton(id: $0.rawValue, label: $0.title) },
            period: Binding(
                get: { period.rawValue },
                set: { period = $0.flatMap(EnergyPeriod.init(rawValue:)) ?? period }
            ),
            allowsCompare: false,
            onPrevious: { anchor = period.interval(containing: anchor, movedBy: -1, calendar: calendar).start },
            onNext: { anchor = period.interval(containing: anchor, movedBy: 1, calendar: calendar).start }
        )
    }

    @ViewBuilder
    private func cards(preferences: EnergyDashboardPreferences, changes: EnergyChanges) -> some View {
        let summary = EnergySummary(preferences: preferences, changes: changes)
        HAEnergyDistributionCard(
            title: L10n.NativeHome.Energy.distribution,
            sources: distributionSources(preferences: preferences, summary: summary),
            consumption: HAEnergyDistributionCard.Item(
                name: L10n.NativeHome.Energy.home,
                icon: .homeIcon,
                value: energy(summary.homeConsumption),
                color: FrontendColors.primaryColor.color
            )
        )
        if preferences.hasElectricity {
            HACard(header: L10n.NativeHome.Energy.usage) {
                HAStatisticsChart(
                    bars: EnergySummary.usage(preferences: preferences, changes: changes).map { usage in
                        HAStatisticsBar(date: usage.start, contributions: [
                            .init(name: L10n.NativeHome.Energy.grid, value: usage.fromGrid),
                            .init(name: L10n.NativeHome.Energy.solar, value: usage.fromSolar),
                            .init(name: L10n.NativeHome.Energy.battery, value: usage.fromBattery),
                        ])
                    },
                    colors: [
                        L10n.NativeHome.Energy.grid: FrontendColors.energyGridConsumptionColor.color,
                        L10n.NativeHome.Energy.solar: FrontendColors.energySolarColor.color,
                        L10n.NativeHome.Energy.battery: FrontendColors.energyBatteryOutColor.color,
                    ],
                    timeZone: presenter.timeZone,
                    unit: chartUnit,
                    domain: interval.start ... interval.end,
                    axisLabel: axisText
                )
                .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
            }
        }
        HAEnergySourcesTable(
            title: L10n.NativeHome.Energy.totals,
            groups: sourceGroups(preferences: preferences, changes: changes),
            totalEnergy: energy(summary.homeConsumption),
            totalCost: preferences.gridPrice.map { cost(summary.gridImport * $0) }
        )
        if !preferences.devices.isEmpty {
            HACard(header: L10n.NativeHome.Energy.devices) {
                HAStatisticsChart(
                    bars: changes.starts.map { start in
                        HAStatisticsBar(date: start, contributions: preferences.devices.map { device in
                            .init(
                                name: name(of: device),
                                value: changes.byStart([device.statistic])[start] ?? 0
                            )
                        })
                    },
                    colors: Dictionary(
                        preferences.devices.enumerated().map { index, device in
                            (name(of: device), Self.deviceColors[index % Self.deviceColors.count].color)
                        },
                        uniquingKeysWith: { first, _ in first }
                    ),
                    timeZone: presenter.timeZone,
                    unit: chartUnit,
                    domain: interval.start ... interval.end,
                    axisLabel: axisText
                )
                .padding([.horizontal, .bottom], DesignSystem.Spaces.two)
            }
        }
    }

    private func distributionSources(
        preferences: EnergyDashboardPreferences,
        summary: EnergySummary
    ) -> [HAEnergyDistributionCard.Item] {
        var items: [HAEnergyDistributionCard.Item] = []
        if !preferences.solar.isEmpty {
            items.append(.init(
                name: L10n.NativeHome.Energy.solar,
                icon: .solarPowerIcon,
                value: energy(summary.solar),
                color: FrontendColors.energySolarColor.color
            ))
        }
        if !preferences.gridImport.isEmpty || !preferences.gridExport.isEmpty {
            items.append(.init(
                name: L10n.NativeHome.Energy.grid,
                icon: .transmissionTowerIcon,
                value: "↓ \(energy(summary.gridImport))\n↑ \(energy(summary.gridExport))",
                color: FrontendColors.energyGridConsumptionColor.color
            ))
        }
        if !preferences.batteryIn.isEmpty || !preferences.batteryOut.isEmpty {
            items.append(.init(
                name: L10n.NativeHome.Energy.battery,
                icon: .batteryOutlineIcon,
                value: "↓ \(energy(summary.batteryIn))\n↑ \(energy(summary.batteryOut))",
                color: FrontendColors.energyBatteryOutColor.color
            ))
        }
        if !preferences.gas.isEmpty {
            items.append(.init(
                name: L10n.NativeHome.Energy.gas,
                icon: .fireIcon,
                value: amount(summary.gas, unit: unit(of: preferences.gas)),
                color: FrontendColors.energyGasColor.color
            ))
        }
        if !preferences.water.isEmpty {
            items.append(.init(
                name: L10n.NativeHome.Energy.water,
                icon: .waterIcon,
                value: amount(summary.water, unit: unit(of: preferences.water)),
                color: FrontendColors.energyWaterColor.color
            ))
        }
        return items
    }

    private func sourceGroups(
        preferences: EnergyDashboardPreferences,
        changes: EnergyChanges
    ) -> [HAEnergySourceGroup] {
        let price = preferences.gridPrice
        func rows(
            _ statistics: [String],
            color: Color,
            suffix: String? = nil,
            priced: Bool = false
        ) -> [HAEnergySourceRow] {
            statistics.map { statistic in
                let total = changes.total([statistic])
                let name = metadata[statistic]?.name ?? statistic
                return HAEnergySourceRow(
                    id: statistic,
                    name: suffix.map { "\(name) · \($0)" } ?? name,
                    color: color,
                    energy: energy(total),
                    cost: priced ? price.map { cost(total * $0) } : nil
                )
            }
        }
        var groups: [HAEnergySourceGroup] = []
        let kinds: [(String, String, [HAEnergySourceRow], [String])] = [
            (
                EnergySourceKind.solar.rawValue,
                L10n.NativeHome.Energy.solar,
                rows(preferences.solar, color: FrontendColors.energySolarColor.color),
                preferences.solar
            ),
            (
                EnergySourceKind.battery.rawValue,
                L10n.NativeHome.Energy.battery,
                rows(preferences.batteryOut, color: FrontendColors.energyBatteryOutColor.color)
                    + rows(
                        preferences.batteryIn,
                        color: FrontendColors.energyBatteryInColor.color,
                        suffix: L10n.NativeHome.Energy.charged
                    ),
                preferences.batteryOut
            ),
            (
                EnergySourceKind.grid.rawValue,
                L10n.NativeHome.Energy.grid,
                rows(preferences.gridImport, color: FrontendColors.energyGridConsumptionColor.color, priced: true)
                    + rows(
                        preferences.gridExport,
                        color: FrontendColors.energyGridReturnColor.color,
                        suffix: L10n.NativeHome.Energy.returned
                    ),
                preferences.gridImport
            ),
        ]
        for (id, title, sourceRows, counted) in kinds where !sourceRows.isEmpty {
            let total = changes.total(counted)
            groups.append(HAEnergySourceGroup(
                id: id,
                title: title,
                rows: sourceRows,
                totalEnergy: energy(total),
                totalCost: id == EnergySourceKind.grid.rawValue ? price.map { cost(total * $0) } : nil
            ))
        }
        for (kind, title, statistics, color) in [
            (EnergySourceKind.gas, L10n.NativeHome.Energy.gas, preferences.gas, FrontendColors.energyGasColor.color),
            (
                EnergySourceKind.water,
                L10n.NativeHome.Energy.water,
                preferences.water,
                FrontendColors.energyWaterColor.color
            ),
        ] where !statistics.isEmpty {
            let unit = unit(of: statistics)
            groups.append(HAEnergySourceGroup(
                id: kind.rawValue,
                title: title,
                rows: statistics.map { statistic in
                    HAEnergySourceRow(
                        id: statistic,
                        name: metadata[statistic]?.name ?? statistic,
                        color: color,
                        energy: amount(changes.total([statistic]), unit: unit)
                    )
                },
                totalEnergy: amount(changes.total(statistics), unit: unit)
            ))
        }
        return groups
    }

    // MARK: - Words and numbers

    /// The stretch shown, in words: "Thursday, December 17", "December 2026"…
    private var intervalText: String {
        let formatter = DateFormatter()
        formatter.locale = presenter.language
        formatter.timeZone = presenter.timeZone
        switch period {
        case .day:
            formatter.setLocalizedDateFormatFromTemplate("EEEEMMMMd")
            return formatter.string(from: interval.start)
        case .week:
            formatter.setLocalizedDateFormatFromTemplate("MMMd")
            let last = interval.end.addingTimeInterval(-1)
            return "\(formatter.string(from: interval.start)) – \(formatter.string(from: last))"
        case .month:
            formatter.setLocalizedDateFormatFromTemplate("MMMMyyyy")
            return formatter.string(from: interval.start)
        case .year:
            formatter.setLocalizedDateFormatFromTemplate("yyyy")
            return formatter.string(from: interval.start)
        }
    }

    /// Energy as the frontend's `formatEnergy` writes it: in Wh below one kWh.
    private func energy(_ kWh: Double) -> String {
        if abs(kWh) < 1 {
            return "\(presenter.number((kWh * 1000).rounded(), decimals: 0)) Wh"
        }
        return amount(kWh, unit: "kWh")
    }

    /// What each bar of a chart covers.
    private var chartUnit: Calendar.Component {
        switch period {
        case .day: .hour
        case .week, .month: .day
        case .year: .month
        }
    }

    /// What a mark of a chart's axis says: the hour in a day, the weekday in a week, the day in a
    /// month, the month in a year.
    private func axisText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = presenter.language
        formatter.timeZone = presenter.timeZone
        switch period {
        case .day: formatter.setLocalizedDateFormatFromTemplate("j")
        case .week: formatter.setLocalizedDateFormatFromTemplate("EEE")
        case .month: formatter.setLocalizedDateFormatFromTemplate("d")
        case .year: formatter.setLocalizedDateFormatFromTemplate("MMM")
        }
        return formatter.string(from: date)
    }

    private func amount(_ value: Double, unit: String?) -> String {
        let number = presenter.number(value, decimals: value < 10 ? 2 : 1)
        return unit.map { "\(number) \($0)" } ?? number
    }

    private func cost(_ value: Double) -> String {
        // Without a currency there is no symbol to put on it.
        guard let currency = viewModel.currency else {
            return presenter.number(value, decimals: 2)
        }
        let formatter = NumberFormatter()
        formatter.locale = presenter.language
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: value)) ?? presenter.number(value, decimals: 2)
    }

    private func unit(of statistics: [String]) -> String? {
        statistics.lazy.compactMap { metadata[$0]?.unit }.first
    }

    private func name(of device: EnergyDashboardPreferences.Device) -> String {
        device.name ?? metadata[device.statistic]?.name ?? device.statistic
    }

    // MARK: - Loading

    private func load(preferences: EnergyDashboardPreferences) async {
        guard !preferences.isEmpty else {
            return
        }
        let statistics = preferences.allStatistics
        if metadata.isEmpty {
            metadata = await viewModel.statisticsMetadata(of: statistics)
        }
        let loaded = await viewModel.energyChanges(of: statistics, in: interval, period: period)
        hasFailed = loaded == nil
        changes = loaded
    }
}

#Preview {
    NativeEnergyPage(viewModel: NativeHomeViewModel(server: ServerFixture.standard), title: "Energy") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
