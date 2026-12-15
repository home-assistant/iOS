import Foundation

/// Cards laid out together: the frontend's `vertical-stack`, `horizontal-stack` and `grid` cards.
public struct LovelaceStackCard: Equatable, Sendable {
    public let title: String?
    public let cards: [LovelaceCard]
    /// How many columns a `grid` card has. The frontend's default is three.
    public let columns: Int

    public init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        self.cards = LovelaceCard.list(from: value["cards"])
        self.columns = max(1, value["columns"]?.intValue ?? 3)
    }
}
