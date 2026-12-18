import Foundation

/// A dot running along a line of the distribution card.
public struct EnergyDistributionDot: Equatable, Sendable {
    public let flow: EnergyDistributionFlow
    /// How many seconds one crossing takes: `6 − flow / all flows × 5`, so bigger flows run faster.
    public let duration: Double

    public init(flow: EnergyDistributionFlow, duration: Double) {
        self.flow = flow
        self.duration = duration
    }
}
