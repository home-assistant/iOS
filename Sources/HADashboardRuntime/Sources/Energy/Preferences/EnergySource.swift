import Foundation
import HADashboardKit

/// One source of the energy dashboard, in the order `energy/get_prefs` lists them.
public enum EnergySource: Equatable, Sendable {
    case grid(EnergyGridSource)
    case solar(EnergySolarSource)
    case battery(EnergyBatterySource)
    case gas(EnergyResourceSource)
    case water(EnergyResourceSource)
    case home(EnergyHomeSource)

    /// Reads one source of `energy/get_prefs`; `nil` for a kind this build does not know or a
    /// source without its meter.
    public init?(value: HADashboardValue) {
        switch value["type"]?.stringValue.map({ EnergySourceKind(rawValue: $0) ?? .unknown }) ?? .unknown {
        case .grid: self = .grid(EnergyGridSource(value: value))
        case .solar:
            guard let source = EnergySolarSource(value: value) else { return nil }
            self = .solar(source)
        case .battery: self = .battery(EnergyBatterySource(value: value))
        case .gas:
            guard let source = EnergyResourceSource(value: value) else { return nil }
            self = .gas(source)
        case .water:
            guard let source = EnergyResourceSource(value: value) else { return nil }
            self = .water(source)
        case .home:
            guard let source = EnergyHomeSource(value: value) else { return nil }
            self = .home(source)
        case .unknown:
            return nil
        }
    }

    public var kind: EnergySourceKind {
        switch self {
        case .grid: .grid
        case .solar: .solar
        case .battery: .battery
        case .gas: .gas
        case .water: .water
        case .home: .home
        }
    }

    /// The live power or flow rate statistic.
    public var rateStatistic: String? {
        switch self {
        case let .grid(source): source.rateStatistic
        case let .solar(source): source.rateStatistic
        case let .battery(source): source.rateStatistic
        case let .gas(source), let .water(source): source.rateStatistic
        case let .home(source): source.rateStatistic
        }
    }

    public var name: String? {
        switch self {
        case let .grid(source): source.name
        case let .solar(source): source.name
        case let .battery(source): source.name
        case let .gas(source), let .water(source): source.name
        case let .home(source): source.name
        }
    }
}
