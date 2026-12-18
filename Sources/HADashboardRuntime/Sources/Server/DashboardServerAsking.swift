import Foundation

/// Whoever can put the dashboards' questions to a server.
public protocol DashboardServerAsking: Sendable {
    /// The server's answer, as JSON. `nil` when it refused the question (it does not know it, or
    /// the user may not ask it), could not be reached, or the task was cancelled.
    func answer(to question: DashboardServerQuestion) async -> HADashboardValue?
}
