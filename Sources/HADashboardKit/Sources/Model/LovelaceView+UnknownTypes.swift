import Foundation

public extension LovelaceView {
    /// Every card of the view, wherever the view keeps it.
    var allCards: [LovelaceCard] {
        cards + sections.flatMap(\.cards) + (sidebar?.sections.flatMap(\.cards) ?? [])
    }

    /// The types of the view's cards that have no model, each once, in order of appearance.
    var unknownCardTypes: [String] {
        var seen = Set<String>()
        return allCards.flatMap(\.unknownTypes).filter { seen.insert($0).inserted }
    }
}
