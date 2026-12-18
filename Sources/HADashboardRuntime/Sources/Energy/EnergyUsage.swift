import Foundation

/// The electricity a home used in one part of a stretch, by where it came from.
public struct EnergyUsage: Equatable, Sendable {
    public let start: Date
    public let fromGrid: Double
    public let fromSolar: Double
    public let fromBattery: Double

    public init(start: Date, fromGrid: Double, fromSolar: Double, fromBattery: Double) {
        self.start = start
        self.fromGrid = fromGrid
        self.fromSolar = fromSolar
        self.fromBattery = fromBattery
    }
}
