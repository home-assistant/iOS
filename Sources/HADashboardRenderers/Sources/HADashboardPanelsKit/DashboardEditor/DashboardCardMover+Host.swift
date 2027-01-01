import Foundation
import HADashboardUIKit

public extension DashboardCardMover {
    /// Lets the cards of a view of a dashboard the server keeps be dragged to each other's places.
    ///
    /// - Parameters:
    ///   - host: Reads the dashboard's configuration afresh, saves it, and draws what it saved.
    ///   - server: Tells the server the dashboard is on from any other the app shows.
    ///   - urlPath: The dashboard's address, `nil` for the overview.
    ///   - viewIndex: The view's place in the dashboard's configuration.
    ///   - drawn: The configuration on the screen, as the server keeps it: what a strategy makes of it
    ///     is not in it, and does not move.
    ///   - queue: Keeps moves that overlap from undoing each other. It outlives the mover.
    ///   - onFailure: Called when the server does not have the card in its new place. The dashboard is
    ///     then to be read again, as what is on the screen may be old. The next move waits for it.
    @MainActor
    init(
        host: some DashboardEditorHost,
        server: String,
        urlPath: String?,
        viewIndex: Int,
        drawn: HADashboardValue,
        queue: DashboardCardMoveQueue,
        onFailure: @escaping @MainActor () async -> Void
    ) {
        self.init(
            viewIndex: viewIndex,
            canMove: { DashboardCardMove.isCard(at: $0, in: drawn) },
            move: { move in
                await queue.add(server: server, urlPath: urlPath) {
                    let store = DashboardEditorServerStore(host: host, urlPath: urlPath)
                    if await !move.save(to: store, drawn: drawn) {
                        await onFailure()
                    }
                }.value
            }
        )
    }
}
