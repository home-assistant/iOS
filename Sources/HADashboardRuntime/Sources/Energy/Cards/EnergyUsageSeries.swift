import Foundation

/// A series of the usage graph.
public struct EnergyUsageSeries: Equatable, Sendable {
    /// The frontend's series id: `<statistic or key>-<kind>`.
    public let id: String
    public let kind: EnergyUsageSeriesKind
    /// The meter it draws, for a series per source; `nil` for the combined and home ones.
    public let statistic: String?
    public let label: EnergyLabel
    /// The shade of its kind's colour: the source's place among the sources of its kind. `nil`
    /// takes the colour itself.
    public let colorIndex: Int?
    /// A bar for every part of the stretch (charge and export negative), or none when the series
    /// is empty: an empty series stays so the stack keeps its order.
    public let points: [EnergyChartPoint]

    public init(
        id: String,
        kind: EnergyUsageSeriesKind,
        statistic: String?,
        label: EnergyLabel,
        colorIndex: Int?,
        points: [EnergyChartPoint]
    ) {
        self.id = id
        self.kind = kind
        self.statistic = statistic
        self.label = label
        self.colorIndex = colorIndex
        self.points = points
    }
}
