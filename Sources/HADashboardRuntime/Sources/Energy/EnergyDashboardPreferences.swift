import Foundation
import HADashboardKit

/// What the energy dashboard is set up to read: the frontend's `EnergyDashboardPreferences`, as far as the
/// native page draws it.
///
/// Each figure is a statistic with a growing sum. Older and newer servers write the grid and the
/// battery in different shapes (`flow_from`/`flow_to` lists, or one statistic each way); both are
/// read into the one here.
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
    /// The devices whose own consumption is measured, by statistic, with the name they are given.
    public var devices: [Device] = []

    /// A device whose own consumption is measured.
    public struct Device: Equatable, Sendable {
        public let statistic: String
        public let name: String?

        public init(statistic: String, name: String? = nil) {
            self.statistic = statistic
            self.name = name
        }
    }

    public init() {}

    /// Reads the reply to `energy/get_prefs`.
    public init(value: HADashboardValue) {
        for source in value["energy_sources"]?.arrayValue ?? [] {
            let from = Self.statistic(source["stat_energy_from"])
            let to = Self.statistic(source["stat_energy_to"])
            switch source["type"]?.stringValue.flatMap(EnergySourceKind.init(rawValue:)) {
            case .grid:
                gridImport += [from].compactMap { $0 }
                    + (source["flow_from"]?.arrayValue ?? []).compactMap { Self.statistic($0["stat_energy_from"]) }
                gridExport += [to].compactMap { $0 }
                    + (source["flow_to"]?.arrayValue ?? []).compactMap { Self.statistic($0["stat_energy_to"]) }
                self.gridPrice = gridPrice ?? source["number_energy_price"]?.doubleValue
                    ?? source["flow_from"]?.arrayValue?.first?["number_energy_price"]?.doubleValue
            case .solar:
                solar += [from].compactMap { $0 }
            case .battery:
                batteryOut += [from].compactMap { $0 }
                batteryIn += [to].compactMap { $0 }
            case .gas:
                gas += [from].compactMap { $0 }
            case .water:
                water += [from].compactMap { $0 }
            case nil:
                break
            }
        }
        self.devices = (value["device_consumption"]?.arrayValue ?? []).compactMap { device in
            Self.statistic(device["stat_consumption"]).map { Device(statistic: $0, name: device["name"]?.stringValue) }
        }
    }

    /// Whether there is anything to show: the frontend sends a home with nothing set up to its
    /// setup wizard.
    public var isEmpty: Bool {
        allStatistics.isEmpty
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

    private static func statistic(_ value: HADashboardValue?) -> String? {
        guard let id = value?.stringValue, !id.isEmpty else {
            return nil
        }
        return id
    }
}
