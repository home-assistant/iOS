#if !os(watchOS)
import Foundation

/// The words written beside the circles of an ``HAEnergyDistributionCard``, already localized:
/// the frontend's `energy_distribution.*` strings, and the home's own name.
public struct HAEnergyDistributionLabels: Equatable, Sendable {
    public var lowCarbon: String
    public var solar: String
    public var gas: String
    public var water: String
    public var grid: String
    public var battery: String
    /// Under the home circle: the home source's name, or the location's.
    public var home: String

    public init(
        lowCarbon: String,
        solar: String,
        gas: String,
        water: String,
        grid: String,
        battery: String,
        home: String
    ) {
        self.lowCarbon = lowCarbon
        self.solar = solar
        self.gas = gas
        self.water = water
        self.grid = grid
        self.battery = battery
        self.home = home
    }
}

extension HAEnergyDistributionLabels: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
