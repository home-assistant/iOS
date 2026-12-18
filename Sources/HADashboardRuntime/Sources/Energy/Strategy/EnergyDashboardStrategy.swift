import Foundation

/// Generates the energy dashboard from what it is set up to read and the cards the user hid:
/// the frontend's `energy-dashboard-strategy` and its view strategies.
public enum EnergyDashboardStrategy {
    /// Finds the area of an entity, through the entity registry then the device registry.
    public typealias AreaOfEntity = (String) -> String?

    /// The tabs in order: Summary (with live power, or at least two of electricity, gas and
    /// water), Electricity, Gas, Water and Now, each when it has something to show; or the setup
    /// view alone when nothing is set up. A tab whose cards are all hidden is dropped, unless
    /// that would drop them all.
    public static func views(
        preferences: EnergyDashboardPreferences?,
        hiddenCards: [String] = [],
        areaOfEntity: AreaOfEntity = { _ in nil }
    ) -> [EnergyDashboardView] {
        guard let prefs = preferences, !needsSetup(prefs) else {
            return [EnergyDashboardView(
                path: .setup,
                sections: [EnergyDashboardSection([EnergyPlacedCard(.setupWizard)])],
                showsDateSelection: false
            )]
        }
        let hidden = Set(hiddenCards)
        let hasEnergy = prefs.hasEnergySource
        let hasWater = prefs.hasWaterSource || prefs.hasWaterDevices
        let hasGas = prefs.hasGasSource || prefs.hasGasDevices

        var candidates: [EnergyViewPath] = []
        if hasEnergy || prefs.hasDeviceConsumption {
            candidates.append(.electricity)
        }
        if hasGas {
            candidates.append(.gas)
        }
        if hasWater {
            candidates.append(.water)
        }
        if prefs.hasNowViewContent {
            candidates.append(.now)
        }
        if prefs.hasPowerSources || [hasEnergy, hasGas, hasWater].filter({ $0 }).count > 1 {
            candidates.insert(.overview, at: 0)
        }

        var paths = candidates.filter { !EnergyCardKey.isViewEmpty($0, preferences: prefs, hidden: hidden) }
        if paths.isEmpty {
            paths = candidates
        }
        return paths.map { view($0, preferences: prefs, hiddenCards: hiddenCards, areaOfEntity: areaOfEntity) }
    }

    /// Whether nothing at all is set up, which shows the setup wizard instead.
    public static func needsSetup(_ preferences: EnergyDashboardPreferences) -> Bool {
        preferences.devices.isEmpty && preferences.sources.isEmpty && !preferences.hasWaterDevices
            && !preferences.hasGasDevices
    }

    /// One tab as its view strategy generates it.
    public static func view(
        _ path: EnergyViewPath,
        preferences: EnergyDashboardPreferences,
        hiddenCards: [String] = [],
        areaOfEntity: AreaOfEntity = { _ in nil }
    ) -> EnergyDashboardView {
        let hidden = Set(hiddenCards)
        let visible = { (key: EnergyCardKey) in key.isVisible(for: preferences, hidden: hidden) }
        switch path {
        case .overview: return overview(preferences, visible: visible)
        case .electricity: return electricity(preferences, visible: visible, areaOfEntity: areaOfEntity)
        case .gas, .water: return resource(path, preferences, visible: visible, areaOfEntity: areaOfEntity)
        case .now: return now(preferences, visible: visible, areaOfEntity: areaOfEntity)
        case .setup: return views(preferences: nil)[0]
        }
    }

    /// Whether the sankeys group devices by floor and area: always, unless a device that is part
    /// of another sits in a different area from it (the frontend's `shouldShowFloorsAndAreas`).
    /// The area is looked up for the statistic the card reads.
    public static func showsFloorsAndAreas(
        _ devices: [EnergyDashboardPreferences.Device],
        statistic key: EnergyDeviceStatistic,
        areaOfEntity: AreaOfEntity
    ) -> Bool {
        let byStatistic = Dictionary(devices.map { ($0.statistic, $0) }, uniquingKeysWith: { first, _ in first })
        for device in devices {
            guard let parentStatistic = device.includedIn, let parent = byStatistic[parentStatistic],
                  let child = device.statistic(key), let parentEntity = parent.statistic(key) else {
                continue
            }
            if let childArea = areaOfEntity(child), let parentArea = areaOfEntity(parentEntity),
               childArea != parentArea {
                return false
            }
        }
        return true
    }

    // MARK: Views

    private static func overview(
        _ prefs: EnergyDashboardPreferences,
        visible: (EnergyCardKey) -> Bool
    ) -> EnergyDashboardView {
        var sections: [EnergyDashboardSection] = []
        if !(prefs.devices.isEmpty && prefs.sources.isEmpty && !prefs.hasGasDevices) {
            sections.append(EnergyDashboardSection([EnergyPlacedCard(.compare, width: .full)], columnSpan: 3))
            let single = { (card: EnergyCard) in sections.append(EnergyDashboardSection([EnergyPlacedCard(card)])) }
            if visible(.overviewDistribution) {
                single(.distribution)
            }
            if visible(.overviewSourcesTable) {
                single(.sourcesTable(types: nil, onlyTotals: true, combine: nil))
            }
            if visible(.overviewPowerSourcesGraph) {
                single(.powerSourcesGraph(combine: true, showsLegend: false))
            }
            if visible(.overviewUsageGraph) {
                single(.usageGraph(combine: true))
            }
            if visible(.overviewGasGraph) {
                single(prefs.hasGasSource ? .gasGraph(combine: true) : .gasSankey(groupByFloorAndArea: true))
            }
            if visible(.overviewWaterGraph) {
                single(prefs.hasWaterSource ? .waterGraph(combine: true) : .waterSankey(groupByFloorAndArea: true))
            }
        }
        return EnergyDashboardView(path: .overview, sections: sections, maxColumns: 3, isDense: true)
    }

    private static func electricity(
        _ prefs: EnergyDashboardPreferences,
        visible: (EnergyCardKey) -> Bool,
        areaOfEntity: AreaOfEntity
    ) -> EnergyDashboardView {
        guard !(prefs.devices.isEmpty && prefs.sources.isEmpty) else {
            return EnergyDashboardView(path: .electricity)
        }
        var sections: [EnergyDashboardSection] = []
        var sidebar: [EnergyCard] = []
        for (key, card) in [
            (EnergyCardKey.electricityDistribution, EnergyCard.distribution),
            (.electricityGridBalance, .gridBalance),
        ] where visible(key) {
            sidebar.append(card)
            sections.append(EnergyDashboardSection([EnergyPlacedCard(card)], onlyOnSmallScreens: true))
        }
        let gauges = EnergyGaugeKind.allCases.filter { visible($0.cardKey) }
        if !gauges.isEmpty {
            sidebar.append(.gaugeGrid(gauges, columns: gauges.count == 1 ? 1 : 2))
            sections.append(EnergyDashboardSection(
                gauges.map { EnergyPlacedCard(.gauge($0), width: gauges.count == 1 ? .automatic : .columns(6)) },
                onlyOnSmallScreens: true
            ))
        }

        var main: [EnergyCard] = [.compare]
        if visible(.electricityUsageGraph) {
            main.append(.usageGraph(combine: nil))
        }
        if visible(.electricitySolarGraph) {
            main.append(.solarGraph(combine: nil))
        }
        if visible(.electricitySourcesTable) {
            main.append(.sourcesTable(types: [.grid, .solar, .battery, .home], onlyTotals: false, combine: nil))
        }
        if visible(.electricityDevicesDetailGraph) {
            main.append(.devicesDetailGraph)
        }
        if visible(.electricityDevicesGraph) {
            main.append(.devicesGraph)
        }
        if visible(.electricitySankey) {
            main.append(.energySankey(
                groupByFloorAndArea: showsFloorsAndAreas(
                    prefs.devices,
                    statistic: .consumption,
                    areaOfEntity: areaOfEntity
                )
            ))
        }
        sections.append(EnergyDashboardSection(main.map { EnergyPlacedCard($0, width: .columns(36)) }, columnSpan: 3))

        return EnergyDashboardView(
            path: .electricity,
            sections: sections,
            sidebar: sidebar,
            showsCombineSourcesToggle: prefs.hasCombinableSources([.grid, .solar, .battery])
        )
    }

    private static func resource(
        _ path: EnergyViewPath,
        _ prefs: EnergyDashboardPreferences,
        visible: (EnergyCardKey) -> Bool,
        areaOfEntity: AreaOfEntity
    ) -> EnergyDashboardView {
        let isGas = path == .gas
        let hasSource = isGas ? prefs.hasGasSource : prefs.hasWaterSource
        let devices = isGas ? prefs.gasDevices : prefs.waterDevices
        guard hasSource || !devices.isEmpty else {
            return EnergyDashboardView(path: path, sections: [EnergyDashboardSection([], columnSpan: 3)], maxColumns: 3)
        }
        var cards = [EnergyPlacedCard(.compare, width: .columns(36))]
        if visible(isGas ? .gasGraph : .waterGraph) {
            cards.append(EnergyPlacedCard(
                isGas ? .gasGraph(combine: nil) : .waterGraph(combine: nil),
                width: .columns(24)
            ))
        }
        if visible(isGas ? .gasSourcesTable : .waterSourcesTable) {
            cards.append(EnergyPlacedCard(
                .sourcesTable(types: [isGas ? .gas : .water], onlyTotals: false, combine: nil),
                width: .columns(12)
            ))
        }
        if visible(isGas ? .gasSankey : .waterSankey) {
            let grouped = showsFloorsAndAreas(devices, statistic: .consumption, areaOfEntity: areaOfEntity)
            cards.append(EnergyPlacedCard(
                isGas ? .gasSankey(groupByFloorAndArea: grouped) : .waterSankey(groupByFloorAndArea: grouped),
                width: .columns(24)
            ))
        }
        return EnergyDashboardView(
            path: path,
            sections: [EnergyDashboardSection(cards, columnSpan: 3)],
            maxColumns: 3,
            showsCombineSourcesToggle: prefs.hasCombinableSources([isGas ? .gas : .water])
        )
    }

    private static func now(
        _ prefs: EnergyDashboardPreferences,
        visible: (EnergyCardKey) -> Bool,
        areaOfEntity: AreaOfEntity
    ) -> EnergyDashboardView {
        guard prefs.hasNowViewContent else {
            return EnergyDashboardView(path: .now, sections: [EnergyDashboardSection([])], showsDateSelection: false)
        }
        var cards: [EnergyCard] = []
        var badges: [EnergyBadge] = []
        if prefs.hasPowerSources {
            badges.append(.powerTotal)
        }
        if visible(.nowPowerSourcesGraph) {
            cards.append(.powerSourcesGraph(combine: nil, showsLegend: true))
        }
        if prefs.hasGasRateSource {
            badges.append(.gasTotal)
        }
        if prefs.hasWaterRateSource {
            badges.append(.waterTotal)
        }
        let batteries = prefs.batterySources.filter { $0.stateOfChargeEntity != nil }
        for battery in batteries {
            badges.append(.batteryStateOfCharge(
                entity: battery.stateOfChargeEntity ?? "",
                name: batteries.count > 1 ? battery.name : nil,
                showsName: batteries.count > 1
            ))
        }
        func grouped(_ devices: [EnergyDashboardPreferences.Device]) -> Bool {
            showsFloorsAndAreas(devices, statistic: .rate, areaOfEntity: areaOfEntity)
        }
        if visible(.nowPowerSankey) {
            cards.append(.powerSankey(groupByFloorAndArea: grouped(prefs.devices)))
        }
        if visible(.nowWaterFlowSankey) {
            cards.append(.waterFlowSankey(groupByFloorAndArea: grouped(prefs.waterDevices)))
        }
        if visible(.nowGasFlowSankey) {
            cards.append(.gasFlowSankey(groupByFloorAndArea: grouped(prefs.gasDevices)))
        }
        return EnergyDashboardView(
            path: .now,
            sections: [EnergyDashboardSection(cards.map { EnergyPlacedCard($0, width: .columns(36)) })],
            badges: badges,
            showsDateSelection: false
        )
    }
}
