#if !os(watchOS)
import SwiftUI

/// One row of an ``HAEnergySourcesTable``, figures already formatted: a meter, a battery direction,
/// a type's total or the total of costs, in the order `hui-energy-sources-table-card` lists them.
public struct HAEnergySourcesTableRow: Identifiable {
    public let id: String
    public let label: String
    /// The swatch's colour: drawn at full strength as its border and at half as its fill. `nil`
    /// leaves the swatch cell empty, as for a type's total row.
    public let color: Color?
    public let energy: String?
    /// The compared period's energy, a second line under `energy` while comparing.
    public let compareEnergy: String?
    public let cost: String?
    public let compareCost: String?
    /// Sets the row in medium weight with a divider above it: the frontend's `total` row.
    public let isTotal: Bool
    /// A tap on the row, which the frontend answers with the meter's details.
    public let onTap: (() -> Void)?

    public init(
        id: String,
        label: String,
        color: Color? = nil,
        energy: String? = nil,
        compareEnergy: String? = nil,
        cost: String? = nil,
        compareCost: String? = nil,
        isTotal: Bool = false,
        onTap: (() -> Void)? = nil
    ) {
        self.id = id
        self.label = label
        self.color = color
        self.energy = energy
        self.compareEnergy = compareEnergy
        self.cost = cost
        self.compareCost = compareCost
        self.isTotal = isTotal
        self.onTap = onTap
    }
}

extension HAEnergySourcesTableRow: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-sources-table-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
