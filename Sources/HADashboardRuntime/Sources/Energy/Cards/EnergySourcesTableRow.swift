import Foundation

/// A row of the sources table ("Totals").
public struct EnergySourcesTableRow: Equatable, Sendable {
    /// What it is about; `nil` for "Total costs".
    public let category: EnergySourcesTableCategory?
    /// The shade of the category's colour its bullet takes (0 is the colour itself, each next
    /// one darker in light mode and lighter in dark mode); `nil` draws no bullet.
    public let colorIndex: Int?
    public let label: EnergyLabel
    /// Whether it sums up rows above it, drawn with a top border and medium weight (unless it has
    /// a bullet, as totals do when the rows above are hidden).
    public let isTotal: Bool
    /// What it measured, and in the compared stretch; `nil` leaves the cell empty. Charging and
    /// export are negative.
    public let energy: Double?
    public let compareEnergy: Double?
    /// What it cost (negative for what export earned); `nil` leaves the cell empty.
    public let cost: Double?
    public let compareCost: Double?
    public let unit: String
    /// The entity tapping it opens: its statistic, unless that is external (has a `:`), the row
    /// sums several meters, or it is a total.
    public let moreInfoEntity: String?

    public init(
        category: EnergySourcesTableCategory?,
        colorIndex: Int?,
        label: EnergyLabel,
        isTotal: Bool = false,
        energy: Double?,
        compareEnergy: Double? = nil,
        cost: Double? = nil,
        compareCost: Double? = nil,
        unit: String,
        moreInfoEntity: String? = nil
    ) {
        self.category = category
        self.colorIndex = colorIndex
        self.label = label
        self.isTotal = isTotal
        self.energy = energy
        self.compareEnergy = compareEnergy
        self.cost = cost
        self.compareCost = compareCost
        self.unit = unit
        self.moreInfoEntity = moreInfoEntity
    }
}
