import Foundation

/// Whether the server reports how much of the grid's electricity is low-carbon: the first entity
/// of the `co2signal` integration whose unit is %. Its absence hides the carbon gauge and the
/// distribution's low-carbon circle.
public enum EnergyCarbonSignal: Equatable, Sendable {
    case none
    /// The entity is registered but has no state yet.
    case withoutState
    case available
}
