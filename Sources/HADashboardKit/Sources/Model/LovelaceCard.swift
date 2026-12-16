import Foundation

/// A card of a dashboard: the frontend's `LovelaceCardConfig`.
public struct LovelaceCard: Equatable, Sendable, Identifiable {
    /// Unique among the cards of one section, and the same for the same card after the dashboard
    /// is generated again, so a list of cards keeps each card's identity.
    public let id: String
    /// The card's `type`, as written: `tile`, `heading`, `custom:mushroom-light-card`.
    public let type: String
    public let content: LovelaceCardContent
    /// The card's own `grid_options`, as written. The size a card ends up with also depends on
    /// what its type asks for, which is for whoever lays the cards out to say.
    public let gridOptions: LovelaceGridOptions
    public let visibility: [LovelaceCondition]
    /// The whole configuration, for what the typed model does not carry.
    public let raw: LovelaceValue

    init(value: LovelaceValue, index: Int) {
        self.type = value["type"]?.stringValue ?? ""
        self.content = LovelaceCardContent(type: type, value: value)
        self.gridOptions = LovelaceGridOptions(card: value)
        self.visibility = LovelaceCondition.list(from: value["visibility"])
        self.raw = value
        let subject = value["entity"]?.stringValue ?? value["area"]?.stringValue
            ?? value["summary"]?.stringValue ?? value["heading"]?.stringValue ?? ""
        self.id = "\(index):\(type):\(subject)"
    }

    static func list(from value: LovelaceValue?) -> [LovelaceCard] {
        (value?.arrayValue ?? []).enumerated().map { index, card in
            LovelaceCard(value: card, index: index)
        }
    }

    /// The entity the card is about, for the cards that are about one.
    public var entityId: String? {
        raw["entity"]?.stringValue
    }
}
