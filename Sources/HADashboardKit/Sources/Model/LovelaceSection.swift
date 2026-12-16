import Foundation

/// A section of a `sections` view: the frontend's `LovelaceSectionConfig`.
public struct LovelaceSection: Equatable, Sendable, Identifiable {
    public let id: String
    /// The section's `type`. `grid` is the only one the frontend has.
    public let type: String
    /// How many of the view's columns the section takes.
    public let columnSpan: Int
    public let cards: [LovelaceCard]
    public let visibility: [LovelaceCondition]
    /// A strategy can hand back a section it wants left out.
    public let isDisabled: Bool
    public let strategy: LovelaceStrategyReference?
    /// The whole configuration, for what the typed model does not carry.
    public let raw: LovelaceValue

    init(value: LovelaceValue, index: Int) {
        self.raw = value
        self.type = value["type"]?.stringValue ?? "grid"
        self.columnSpan = max(1, value["column_span"]?.intValue ?? 1)
        var cards = LovelaceCard.list(from: value["cards"])
        // A `title` is the deprecated way to head a section; the frontend turns it into a heading.
        if let title = value["title"]?.stringValue, !title.isEmpty {
            cards.insert(LovelaceCard(value: ["type": "heading", "heading": .string(title)], index: -1), at: 0)
        }
        self.cards = cards
        self.visibility = LovelaceCondition.list(from: value["visibility"])
        self.isDisabled = value["disabled"]?.boolValue ?? false
        self.strategy = LovelaceStrategyReference(value: value["strategy"])
        self.id = "\(index):\(cards.first?.id ?? type)"
    }

    static func list(from value: LovelaceValue?) -> [LovelaceSection] {
        (value?.arrayValue ?? []).enumerated().map { index, section in
            LovelaceSection(value: section, index: index)
        }
    }
}
