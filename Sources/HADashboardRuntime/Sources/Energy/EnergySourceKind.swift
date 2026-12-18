import Foundation

/// A kind of meter the energy dashboard reads, as `energy/get_prefs` names it.
public enum EnergySourceKind: String, CaseIterable, Sendable {
    case grid
    case solar
    case battery
    case gas
    case water
}
