#if !os(watchOS)
import Foundation

/// What the grid circle of an ``HAEnergyDistributionCard`` reads, already formatted.
public struct HAEnergyDistributionGrid: Equatable, Sendable {
    /// Energy taken from the grid, written after a → when something was also returned.
    public var imported: String
    /// Energy returned to the grid, written after a ← above the import. `nil` when no grid source
    /// can return energy, which also drops the → and the solar-to-grid line.
    public var returned: String?

    public init(imported: String, returned: String? = nil) {
        self.imported = imported
        self.returned = returned
    }
}

extension HAEnergyDistributionGrid: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-distribution-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
