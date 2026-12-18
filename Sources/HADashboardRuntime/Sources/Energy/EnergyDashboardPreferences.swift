import Foundation
import HADashboardKit

/// What the energy dashboard is set up to read: the frontend's `EnergyPreferences`.
///
/// `sources` holds every source as the server lists it, which the strategy and the cards read.
/// The flat lists of statistics before it are what the first native page was drawn from; they
/// are filled from the same reply. Older and newer servers write the grid in different shapes
/// (`flow_from`/`flow_to` lists, or one source per connection); both are read into the newer one.
public struct EnergyDashboardPreferences: Equatable, Sendable {
    /// Electricity taken from the grid, and sent back to it.
    public var gridImport: [String] = []
    public var gridExport: [String] = []
    public var solar: [String] = []
    /// Electricity that went into the home batteries, and that came out of them.
    public var batteryIn: [String] = []
    public var batteryOut: [String] = []
    public var gas: [String] = []
    public var water: [String] = []
    /// What one kWh from the grid costs, where it is a fixed price.
    public var gridPrice: Double?
    /// The devices whose own electricity consumption is measured, in the order they are set up.
    public var devices: [Device] = []
    /// Every source, in the order the server lists them.
    public var sources: [EnergySource] = []
    /// The devices whose own water and gas use is measured.
    public var waterDevices: [Device] = []
    public var gasDevices: [Device] = []

    /// A device whose own consumption is measured: the frontend's
    /// `DeviceConsumptionEnergyPreference`.
    public struct Device: Equatable, Sendable {
        /// The meter of what it used.
        public let statistic: String
        public let name: String?
        /// Its live power or flow rate.
        public let rateStatistic: String?
        /// The device whose meter this one's use is already part of, by that device's statistic.
        public let includedIn: String?

        public init(statistic: String, name: String? = nil, rateStatistic: String? = nil, includedIn: String? = nil) {
            self.statistic = statistic
            self.name = name
            self.rateStatistic = rateStatistic
            self.includedIn = includedIn
        }

        init?(value: HADashboardValue) {
            guard let statistic = EnergyDashboardPreferences.statistic(value["stat_consumption"]) else {
                return nil
            }
            self.init(
                statistic: statistic,
                name: EnergyDashboardPreferences.statistic(value["name"]),
                rateStatistic: EnergyDashboardPreferences.statistic(value["stat_rate"]),
                includedIn: EnergyDashboardPreferences.statistic(value["included_in_stat"])
            )
        }

        /// What cards call it: the name the user set, else its device's name. The app adds the
        /// entity's name when two meters of one device would share a label
        /// (`computeAmbiguousEnergyDevices`).
        public var label: EnergyLabel {
            name.map(EnergyLabel.name) ?? .device(statistic)
        }

        /// What a card that shows this device reads: its meter, or its live rate.
        public func statistic(_ key: EnergyDeviceStatistic) -> String? {
            switch key {
            case .consumption: statistic
            case .rate: rateStatistic
            }
        }
    }

    public init() {}

    /// Builds the preferences from their sources and devices, as the server would list them.
    public init(
        sources: [EnergySource],
        devices: [Device] = [],
        waterDevices: [Device] = [],
        gasDevices: [Device] = []
    ) {
        self.sources = sources
        self.devices = devices
        self.waterDevices = waterDevices
        self.gasDevices = gasDevices
        fillStatistics()
    }

    /// Reads the reply to `energy/get_prefs`.
    public init(value: HADashboardValue) {
        for source in value["energy_sources"]?.arrayValue ?? [] {
            if source["type"]?.stringValue == EnergySourceKind.grid.rawValue,
               source["flow_from"] != nil || source["flow_to"] != nil {
                sources += Self.olderGrid(source)
            } else if let energySource = EnergySource(value: source) {
                sources.append(energySource)
            }
        }
        let devices = { (key: String) in (value[key]?.arrayValue ?? []).compactMap(Device.init(value:)) }
        self.devices = devices("device_consumption")
        self.waterDevices = devices("device_consumption_water")
        self.gasDevices = devices("device_consumption_gas")
        fillStatistics()
    }

    /// An older server's grid: one source with lists of import and export meters, each read as a
    /// connection of its own.
    private static func olderGrid(_ source: HADashboardValue) -> [EnergySource] {
        let imports = (source["flow_from"]?.arrayValue ?? []).compactMap { flow -> EnergySource? in
            guard let meter = statistic(flow["stat_energy_from"]) else { return nil }
            return .grid(EnergyGridSource(
                importStatistic: meter,
                costStatistic: statistic(flow["stat_cost"]),
                priceEntity: statistic(flow["entity_energy_price"]),
                priceNumber: flow["number_energy_price"]?.doubleValue
            ))
        }
        let exports = (source["flow_to"]?.arrayValue ?? []).compactMap { flow -> EnergySource? in
            guard let meter = statistic(flow["stat_energy_to"]) else { return nil }
            return .grid(EnergyGridSource(
                exportStatistic: meter,
                compensationStatistic: statistic(flow["stat_compensation"]),
                exportPriceEntity: statistic(flow["entity_energy_price"]),
                exportPriceNumber: flow["number_energy_price"]?.doubleValue
            ))
        }
        return imports + exports
    }

    private mutating func fillStatistics() {
        for source in sources {
            switch source {
            case let .grid(grid):
                gridImport += [grid.importStatistic].compactMap { $0 }
                gridExport += [grid.exportStatistic].compactMap { $0 }
                if grid.importStatistic != nil {
                    gridPrice = gridPrice ?? grid.priceNumber
                }
            case let .solar(solar):
                self.solar.append(solar.statistic)
            case let .battery(battery):
                batteryOut += battery.dischargeStatistics
                batteryIn += battery.chargeStatistics
            case let .gas(gas):
                self.gas.append(gas.statistic)
            case let .water(water):
                self.water.append(water.statistic)
            case .home:
                break
            }
        }
    }

    /// Whether there is anything to show: the frontend sends a home with nothing set up to its
    /// setup wizard.
    public var isEmpty: Bool {
        allStatistics.isEmpty && sources.isEmpty && waterDevices.isEmpty && gasDevices.isEmpty
    }

    /// Whether any electricity is measured, which the electricity sections are about.
    public var hasElectricity: Bool {
        !(gridImport.isEmpty && gridExport.isEmpty && solar.isEmpty && batteryIn.isEmpty && batteryOut.isEmpty)
    }

    /// Every statistic the dashboard reads, once each.
    public var allStatistics: [String] {
        var seen: Set<String> = []
        return (gridImport + gridExport + solar + batteryIn + batteryOut + gas + water + devices.map(\.statistic))
            .filter { seen.insert($0).inserted }
    }

    static func statistic(_ value: HADashboardValue?) -> String? {
        guard let id = value?.stringValue, !id.isEmpty else {
            return nil
        }
        return id
    }
}
