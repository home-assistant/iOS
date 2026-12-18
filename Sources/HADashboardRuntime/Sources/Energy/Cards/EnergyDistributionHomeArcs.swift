import Foundation

/// The arcs of the ring around the distribution card's home circle, as shares of the ring from 0
/// to 1: the frontend's `computeEnergyDistributionHomeCircleArcs` divided by the circumference.
///
/// The ring is shared by what the home used from the sun, the batteries and the grid (so it
/// always closes, even when hourly splits add up to more than the net use). An arc is `nil` when
/// it is not drawn; with none at all the home keeps its plain border. Starting at three o'clock
/// and running clockwise: grid (high-carbon), low-carbon, battery, solar.
public struct EnergyDistributionHomeArcs: Equatable, Sendable {
    public let solar: Double?
    public let battery: Double?
    /// The grid's share, or its high-carbon part when the low-carbon one is known.
    public let grid: Double?
    public let lowCarbon: Double?

    public init(solar: Double? = nil, battery: Double? = nil, grid: Double? = nil, lowCarbon: Double? = nil) {
        self.solar = solar
        self.battery = battery
        self.grid = grid
        self.lowCarbon = lowCarbon
    }

    public init(
        usedSolar: Double,
        usedBattery: Double,
        usedGrid: Double,
        hasSolar: Bool,
        hasGrid: Bool,
        highCarbonConsumption: Double?
    ) {
        let solar = max(usedSolar, 0)
        let battery = max(usedBattery, 0)
        let grid = max(usedGrid, 0)
        let total = solar + battery + grid
        guard total > 0 else {
            self.init()
            return
        }
        var lowCarbon: Double?
        var gridShare: Double?
        if hasGrid {
            if let highCarbonConsumption {
                let highCarbon = min(max(highCarbonConsumption, 0), grid)
                gridShare = highCarbon / total
                lowCarbon = (grid - highCarbon) / total
            } else {
                gridShare = grid / total
            }
        }
        self.init(
            solar: hasSolar ? solar / total : nil,
            battery: battery > 0 ? battery / total : nil,
            grid: gridShare,
            lowCarbon: lowCarbon
        )
    }

    /// Whether the segmented ring replaces the plain border: a solar or low-carbon arc exists.
    public var isSegmented: Bool {
        solar != nil || lowCarbon != nil
    }
}
