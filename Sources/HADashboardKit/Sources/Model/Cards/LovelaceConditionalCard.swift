import Foundation

/// A card shown only while conditions hold: the frontend's `ConditionalCardConfig`.
public struct LovelaceConditionalCard: Equatable, Sendable {
    public let conditions: [LovelaceCondition]
    public let card: LovelaceCard

    public init?(value: LovelaceValue) {
        guard let card = value["card"] else {
            return nil
        }
        self.conditions = LovelaceCondition.list(from: value["conditions"])
        self.card = LovelaceCard(value: card, index: 0)
    }
}
