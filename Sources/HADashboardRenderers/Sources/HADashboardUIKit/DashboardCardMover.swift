import SwiftUI

/// Lets the cards of a view be dragged to each other's places. The app sets it, with
/// ``SwiftUI/EnvironmentValues/dashboardCardMover``, where the user may edit the dashboard.
public struct DashboardCardMover {
    private let viewIndex: Int
    private let canMove: (DashboardConfigPath) -> Bool
    private let move: @MainActor (DashboardCardMove) async -> Void

    /// - Parameters:
    ///   - viewIndex: The view's place in the dashboard's configuration.
    ///   - canMove: Whether what is at a place is a card of the configuration.
    ///   - move: Called when a card is dropped in another place. It is over once the dashboard is drawn
    ///     with the card there, or the card is to go back.
    public init(
        viewIndex: Int,
        canMove: @escaping (DashboardConfigPath) -> Bool,
        move: @escaping @MainActor (DashboardCardMove) async -> Void
    ) {
        self.viewIndex = viewIndex
        self.canMove = canMove
        self.move = move
    }

    /// Where a card is in the configuration, when it can be moved.
    ///
    /// - Parameter list: The list the card is in, from its view on.
    func place(of card: HADashboardCard, in list: DashboardConfigPath?) -> DashboardConfigPath? {
        guard let list, let index = card.configIndex else {
            return nil
        }
        let path = DashboardConfigPath.view(viewIndex).appending(list).appending(.index(index))
        return canMove(path) ? path : nil
    }

    /// The view whose cards are moved.
    var viewPath: DashboardConfigPath {
        .view(viewIndex)
    }

    /// Whether what a move is about is a card of the configuration.
    func canPerform(_ move: DashboardCardMove) -> Bool {
        canMove(move.source)
    }

    @MainActor
    func perform(_ move: DashboardCardMove) async {
        await self.move(move)
    }
}
