import HADashboardUIKit

/// A server that answers a save only when a test says so.
@MainActor
final class SlowSaveServer<Value> {
    typealias Answer = Result<HADashboardValue, SystemPagesServerError>

    /// What was sent, oldest first.
    private(set) var received: [Value] = []
    private var pending: CheckedContinuation<Answer, Never>?

    func save(_ value: Value) async -> Answer {
        received.append(value)
        return await withCheckedContinuation { pending = $0 }
    }

    /// Waits until a save is on its way.
    func waitForRequest() async {
        while pending == nil {
            await Task.yield()
        }
    }

    func answer(_ answer: Answer = .success(.null)) {
        pending?.resume(returning: answer)
        pending = nil
    }
}
