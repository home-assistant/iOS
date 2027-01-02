#if os(tvOS)
extension HADashboardCard {
    /// Whether the card has a place on a television.
    ///
    /// The summaries of repairs, updates and discovered devices only lead to settings pages, which are not
    /// there. A custom card is drawn by code only a browser runs, so all there can be is a placeholder.
    ///
    /// - Parameter showsCustomCards: Whether custom cards get their placeholder.
    func isOnTV(showsCustomCards: Bool) -> Bool {
        switch content {
        case .repairs, .updates, .discoveredDevices:
            return false
        case .unknown:
            return showsCustomCards || !isCustom
        case let .conditional(conditional):
            return conditional.card.isOnTV(showsCustomCards: showsCustomCards)
        case let .verticalStack(stack), let .horizontalStack(stack), let .grid(stack):
            return stack.cards.isEmpty || stack.cards.contains { $0.isOnTV(showsCustomCards: showsCustomCards) }
        default:
            return true
        }
    }

    /// Whether the card is one the user added to the frontend.
    private var isCustom: Bool {
        type.hasPrefix("custom:")
    }

    /// Whether it is one of the home's summaries: lights, climate, security…
    var isHomeSummary: Bool {
        if case .homeSummary = content {
            return true
        }
        return false
    }

    var isHeading: Bool {
        if case .heading = content {
            return true
        }
        return false
    }
}
#endif
