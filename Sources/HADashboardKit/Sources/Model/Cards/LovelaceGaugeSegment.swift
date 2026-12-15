import Foundation

/// Where a colour of a gauge starts. `GaugeSegment` in the frontend.
public struct LovelaceGaugeSegment: Equatable, Sendable {
    public let from: Double
    public let color: String

    public init(from: Double, color: String) {
        self.from = from
        self.color = color
    }
}
