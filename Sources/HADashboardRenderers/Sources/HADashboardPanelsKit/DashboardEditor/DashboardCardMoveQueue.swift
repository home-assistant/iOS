/// Does the card moves of a dashboard one after the other.
///
/// A dashboard is saved as a whole. Of two moves that read it at the same time, the last one saved
/// would undo the other, so each only begins once the one before it is stored and drawn.
///
/// The app keeps one for all its windows, which may show the same dashboard: a ``DashboardCardMover``
/// is made again each time a dashboard is drawn.
@MainActor
public final class DashboardCardMoveQueue {
    /// A dashboard, among those of every server.
    private struct Dashboard: Hashable {
        let server: String
        let urlPath: String?
    }

    private var last: [Dashboard: Task<Void, Never>] = [:]

    public init() {}

    /// Does a move once those of the same dashboard before it are done.
    @discardableResult
    func add(
        server: String,
        urlPath: String?,
        _ move: @escaping @MainActor () async -> Void
    ) -> Task<Void, Never> {
        let dashboard = Dashboard(server: server, urlPath: urlPath)
        let previous = last[dashboard]
        let task = Task {
            await previous?.value
            await move()
        }
        last[dashboard] = task
        return task
    }
}
