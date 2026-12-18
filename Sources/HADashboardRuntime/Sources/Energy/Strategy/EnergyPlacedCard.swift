import Foundation

/// A card in a section, with its width.
public struct EnergyPlacedCard: Equatable, Sendable {
    public let card: EnergyCard
    public let width: EnergyCardWidth

    public init(_ card: EnergyCard, width: EnergyCardWidth = .automatic) {
        self.card = card
        self.width = width
    }
}
