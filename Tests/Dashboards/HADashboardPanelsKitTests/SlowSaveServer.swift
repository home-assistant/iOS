@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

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
    func waitForRequest() async throws {
        try await Self.wait(until: { pending != nil }, "No save was sent")
    }

    /// It did not come.
    struct TimedOut: Error {
        let what: String
    }

    /// Waits for something the saves bring about. Throws when it does not come, which ends the test there
    /// rather than have it wait for what follows.
    static func wait(until isMet: @MainActor () -> Bool, _ failure: String) async throws {
        let deadline = ContinuousClock.now + .seconds(20)
        while !isMet() {
            guard ContinuousClock.now < deadline, !Task.isCancelled else {
                throw TimedOut(what: failure)
            }
            await Task.yield()
        }
    }

    func answer(_ answer: Answer = .success(.null)) {
        pending?.resume(returning: answer)
        pending = nil
    }
}
