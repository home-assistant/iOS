import Foundation

/// A series of the "Individual devices detail" chart: a device, or what the devices do not
/// account for.
public struct EnergyDeviceSeries: Equatable, Sendable {
    /// The device's meter; `nil` for the untracked and over-reported series.
    public let statistic: String?
    public let label: EnergyLabel
    /// The device's place among the devices as they are set up, which picks its colour from the
    /// graph palette (`--graph-color-<n + 1>`); `nil` for the untracked and over-reported series,
    /// drawn in `--history-unknown-color`.
    public let paletteIndex: Int?
    /// The bars, in order of their starts.
    public let points: [EnergyChartPoint]

    public init(statistic: String?, label: EnergyLabel, paletteIndex: Int?, points: [EnergyChartPoint]) {
        self.statistic = statistic
        self.label = label
        self.paletteIndex = paletteIndex
        self.points = points
    }

    /// What the legend shows next to it: the sum of its bars, `nil` without any.
    public var total: Double? {
        points.isEmpty ? nil : points.reduce(0) { $0 + $1.value }
    }
}
