import Foundation

/// What the meters read in one part of a stretch (or one moment, for power), before it is split
/// into flows: the frontend's `ConsumptionInput`. A meter that is not set up is `nil`, which is
/// not the same as one that read 0.
public struct EnergyFlowInput: Equatable, Sendable {
    public var fromGrid: Double?
    public var toGrid: Double?
    public var solar: Double?
    /// What went into and came out of the batteries set up with totals.
    public var toBattery: Double?
    public var fromBattery: Double?

    public init(
        fromGrid: Double? = nil,
        toGrid: Double? = nil,
        solar: Double? = nil,
        toBattery: Double? = nil,
        fromBattery: Double? = nil
    ) {
        self.fromGrid = fromGrid
        self.toGrid = toGrid
        self.solar = solar
        self.toBattery = toBattery
        self.fromBattery = fromBattery
    }
}
