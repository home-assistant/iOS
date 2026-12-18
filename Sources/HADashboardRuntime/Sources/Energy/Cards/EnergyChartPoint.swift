import Foundation

/// One bar of an energy chart: the start of its part of the stretch and its value.
public struct EnergyChartPoint: Equatable, Sendable {
    public let start: Date
    public let value: Double

    public init(start: Date, value: Double) {
        self.start = start
        self.value = value
    }
}
