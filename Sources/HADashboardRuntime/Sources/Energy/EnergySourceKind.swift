import Foundation

/// A kind of meter the energy dashboard reads, as `energy/get_prefs` names it.
public enum EnergySourceKind: String, CaseIterable, Sendable {
    case grid
    case solar
    case battery
    case gas
    case water
    /// A meter of what the whole home used.
    case home
    /// A kind this build does not know; its source is left out.
    case unknown
}
