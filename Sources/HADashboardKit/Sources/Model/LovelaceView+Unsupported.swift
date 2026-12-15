import Foundation

public extension LovelaceView {
    /// Every card of the view, wherever the view keeps it.
    var allCards: [LovelaceCard] {
        cards + sections.flatMap(\.cards) + (sidebar?.sections.flatMap(\.cards) ?? [])
    }

    /// The types of the view's cards that have no model, each once, in order of appearance.
    var unsupportedCardTypes: [String] {
        var seen = Set<String>()
        return allCards.flatMap(\.unsupportedTypes).filter { seen.insert($0).inserted }
    }
}
