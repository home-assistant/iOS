#if !os(watchOS)
import Foundation

/// The header of an ``HAEnergySourcesTable``, already localized: "Source", "Energy" and, when any
/// shown source has a price, "Cost", with the "Previous energy" / "Previous cost" second lines the
/// frontend adds while comparing.
public struct HAEnergySourcesTableColumns: Equatable, Sendable {
    public var source: String
    public var energy: String
    /// `nil` hides the cost column, header and cells alike.
    public var cost: String?
    public var previousEnergy: String?
    public var previousCost: String?

    public init(
        source: String,
        energy: String,
        cost: String? = nil,
        previousEnergy: String? = nil,
        previousCost: String? = nil
    ) {
        self.source = source
        self.energy = energy
        self.cost = cost
        self.previousEnergy = previousEnergy
        self.previousCost = previousCost
    }
}

extension HAEnergySourcesTableColumns: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-sources-table-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
