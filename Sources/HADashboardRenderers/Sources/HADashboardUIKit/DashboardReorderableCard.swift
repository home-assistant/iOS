/// A card as it is drawn in a collection that can be reordered, with a name of its own in the view.
struct DashboardReorderableCard: Identifiable, Equatable {
    let id: String
    let card: HADashboardCard

    /// - Parameter scope: Tells the cards of a section from those of the others, which may have the same.
    init(_ card: HADashboardCard, scope: String) {
        self.id = "\(scope)/\(card.id)"
        self.card = card
    }

    static func == (lhs: DashboardReorderableCard, rhs: DashboardReorderableCard) -> Bool {
        lhs.id == rhs.id && lhs.card.configIndex == rhs.card.configIndex
    }

    /// A card whose configuration says what a hold does keeps the hold for that. It still makes room for
    /// the others.
    var canBeDragged: Bool {
        card.raw["hold_action"] == nil
    }
}
