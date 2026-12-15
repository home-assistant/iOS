import Foundation

/// Which name of an entity a card shows: the frontend's `EntityNameType`.
public enum LovelaceEntityNameType: String, Equatable, Sendable {
    /// The entity's own name, without its device's in front.
    case entity
    case device
    case area
    case floor
    case unknown
}
