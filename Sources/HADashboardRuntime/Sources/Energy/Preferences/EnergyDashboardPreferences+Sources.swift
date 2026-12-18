import Foundation

/// The sources by kind, and the questions the strategy asks of them: the frontend's predicates in
/// `energy-cards.ts` and `energy.ts`.
public extension EnergyDashboardPreferences {
    var gridSources: [EnergyGridSource] {
        sources.compactMap { if case let .grid(source) = $0 { source } else { nil } }
    }

    var solarSources: [EnergySolarSource] {
        sources.compactMap { if case let .solar(source) = $0 { source } else { nil } }
    }

    var batterySources: [EnergyBatterySource] {
        sources.compactMap { if case let .battery(source) = $0 { source } else { nil } }
    }

    var gasSources: [EnergyResourceSource] {
        sources.compactMap { if case let .gas(source) = $0 { source } else { nil } }
    }

    var waterSources: [EnergyResourceSource] {
        sources.compactMap { if case let .water(source) = $0 { source } else { nil } }
    }

    var homeSources: [EnergyHomeSource] {
        sources.compactMap { if case let .home(source) = $0 { source } else { nil } }
    }

    /// A grid connection that imports or exports.
    var hasGridSource: Bool {
        gridSources.contains { $0.importStatistic != nil || $0.exportStatistic != nil }
    }

    /// A grid connection that exports.
    var hasReturn: Bool {
        gridSources.contains { $0.exportStatistic != nil }
    }

    var hasSolar: Bool { !solarSources.isEmpty }
    var hasBattery: Bool { !batterySources.isEmpty }
    var hasHomeSource: Bool { !homeSources.isEmpty }
    var hasGasSource: Bool { !gasSources.isEmpty }
    var hasWaterSource: Bool { !waterSources.isEmpty }

    /// Any electricity source: grid, solar, battery or home.
    var hasEnergySource: Bool {
        hasGridSource || hasSolar || hasBattery || hasHomeSource
    }

    var hasDeviceConsumption: Bool { !devices.isEmpty }
    var hasWaterDevices: Bool { !waterDevices.isEmpty }
    var hasGasDevices: Bool { !gasDevices.isEmpty }

    /// Any electricity source with live power.
    var hasPowerSources: Bool {
        sources.contains { source in
            switch source {
            case let .grid(grid): grid.rateStatistic != nil || grid.hasPowerConfig
            case .solar, .battery, .home: source.rateStatistic != nil
            case .gas, .water: false
            }
        }
    }

    var hasPowerDevices: Bool { devices.contains { $0.rateStatistic != nil } }
    var hasWaterRateDevices: Bool { waterDevices.contains { $0.rateStatistic != nil } }
    var hasGasRateDevices: Bool { gasDevices.contains { $0.rateStatistic != nil } }
    var hasWaterRateSource: Bool { waterSources.contains { $0.rateStatistic != nil } }
    var hasGasRateSource: Bool { gasSources.contains { $0.rateStatistic != nil } }

    /// Whether the Now view has any live power or flow rate to show.
    var hasNowViewContent: Bool {
        hasPowerSources || hasPowerDevices || hasWaterRateSource || hasWaterRateDevices || hasGasRateSource
            || hasGasRateDevices
    }

    /// Whether some kind of source is set up more than once among the given kinds (all when
    /// `nil`), which is what makes combining sources mean anything: the frontend's
    /// `hasCombinableEnergySources`.
    func hasCombinableSources(_ kinds: [EnergySourceKind]? = nil) -> Bool {
        let picked = sources.map(\.kind).filter { kinds?.contains($0) ?? true }
        return Set(picked).count < picked.count
    }

    /// The combine flag a collection holds, as cards see it: only while some kind is set up twice
    /// (the frontend's `withCombineSources`).
    func effectiveCombineSources(_ flag: Bool?) -> Bool? {
        hasCombinableSources() ? flag : nil
    }

    /// Every energy, gas and water statistic `recorder/statistics_during_period` is asked for
    /// (`change`), with the cost statistics: the frontend's `getReferencedStatisticIds`.
    func referencedStatistics(info: EnergyInfo = EnergyInfo(), kinds: [EnergySourceKind]? = nil) -> [String] {
        var ids: [String] = []
        let included = { (kind: EnergySourceKind) in kinds?.contains(kind) ?? true }
        for source in sources where included(source.kind) {
            switch source {
            case let .solar(solar):
                ids.append(solar.statistic)
            case let .home(home):
                ids.append(home.statistic)
            case let .gas(resource), let .water(resource):
                ids.append(resource.statistic)
                ids += [resource.costStatistic, info.costSensors[resource.statistic]].compactMap { $0 }
            case let .battery(battery):
                ids += battery.dischargeStatistics + battery.chargeStatistics
            case let .grid(grid):
                if let meter = grid.importStatistic {
                    ids += [meter, grid.costStatistic, info.costSensors[meter]].compactMap { $0 }
                }
                if let meter = grid.exportStatistic {
                    ids += [meter, grid.compensationStatistic, info.costSensors[meter]].compactMap { $0 }
                }
            }
        }
        if kinds == nil {
            ids += (devices + waterDevices + gasDevices).map(\.statistic)
        } else {
            if included(.water) { ids += waterDevices.map(\.statistic) }
            if included(.gas) { ids += gasDevices.map(\.statistic) }
        }
        return ids
    }

    /// Every live power and flow rate statistic (`mean`, in kW for power): the frontend's
    /// `getReferencedStatisticIdsPower`.
    var referencedRateStatistics: [String] {
        sources.compactMap(\.rateStatistic) + (devices + waterDevices + gasDevices).compactMap(\.rateStatistic)
    }
}
