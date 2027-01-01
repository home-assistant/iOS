/// The cards of a view by the collection they are drawn in, and what dropping one between the others
/// does: to what is drawn, and to the configuration.
struct DashboardCardArrangement: Equatable {
    /// Where a card is dropped in a collection.
    enum Position: Equatable {
        case before(DashboardReorderableCard.ID)
        case end
    }

    private(set) var cards: [DashboardCardCollection: [DashboardReorderableCard]]

    init(_ cards: [DashboardCardCollection: [DashboardReorderableCard]]) {
        self.cards = cards
    }

    /// The same with a card somewhere else; `nil` when it stays where it is.
    func moving(
        _ id: DashboardReorderableCard.ID,
        to position: Position,
        in collection: DashboardCardCollection
    ) -> DashboardCardArrangement? {
        guard let source = self.collection(of: id), let card = cards[source]?.first(where: { $0.id == id }),
              cards[collection] != nil, position != .before(id) else {
            return nil
        }
        var moved = self
        moved.cards[source]?.removeAll { $0.id == id }
        let index = switch position {
        case let .before(next): moved.cards[collection]?.firstIndex { $0.id == next }
        case .end: moved.cards[collection]?.endIndex
        }
        guard let index else {
            return nil
        }
        moved.cards[collection]?.insert(card, at: index)
        return moved == self ? nil : moved
    }

    /// The same with a card in the place another one has now, which makes room for it: the other goes to
    /// the side the card comes from.
    func moving(_ id: DashboardReorderableCard.ID, toPlaceOf other: DashboardReorderableCard.ID) -> Self? {
        guard let collection = collection(of: other), let cards = cards[collection],
              let place = cards.firstIndex(where: { $0.id == other }) else {
            return nil
        }
        guard let own = cards.firstIndex(where: { $0.id == id }), own < place else {
            return moving(id, to: .before(other), in: collection)
        }
        let next = place + 1
        return moving(id, to: next < cards.endIndex ? .before(cards[next].id) : .end, in: collection)
    }

    /// Where a card is: the collection, and the card after it.
    func position(of id: DashboardReorderableCard.ID) -> (collection: DashboardCardCollection, position: Position)? {
        guard let collection = collection(of: id), let cards = cards[collection],
              let index = cards.firstIndex(where: { $0.id == id }) else {
            return nil
        }
        return (collection, index + 1 < cards.endIndex ? .before(cards[index + 1].id) : .end)
    }

    /// What the drop changes in the configuration of the view at `view`; `nil` for one that changes
    /// nothing, or that is of a card the configuration does not have.
    func move(
        _ id: DashboardReorderableCard.ID,
        to position: Position,
        in collection: DashboardCardCollection,
        view: DashboardConfigPath
    ) -> DashboardCardMove? {
        guard moving(id, to: position, in: collection) != nil, let origin = self.collection(of: id),
              let from = cards[origin]?.first(where: { $0.id == id })?.card.configIndex else {
            return nil
        }
        let others = (cards[collection] ?? []).filter { $0.id != id }
        let source = view.appending(origin.list).appending(.index(from))
        let list = view.appending(collection.list)
        // The card it goes before, or after when it is put at the end.
        let neighbor: Int?
        var index: Int
        switch position {
        case let .before(next):
            neighbor = others.first { $0.id == next }?.card.configIndex
            guard let neighbor else {
                return nil
            }
            index = neighbor
        case .end:
            neighbor = others.last?.card.configIndex
            index = neighbor.map { $0 + 1 } ?? 0
        }
        // Within a list a place is where the card ends up: taken from before it, the rest moves up.
        if origin.list == collection.list, from < index {
            index -= 1
        }
        return DashboardCardMove(
            from: source,
            to: list.appending(.index(index)),
            beside: neighbor.map { list.appending(.index($0)) }
        )
    }

    func collection(of id: DashboardReorderableCard.ID) -> DashboardCardCollection? {
        cards.first { $0.value.contains { $0.id == id } }?.key
    }
}
