import Foundation
@testable import Shared
import Testing

/// Covers the finish broadcast the Sync button waits on: a queued update that is discarded before it
/// ever runs must still report itself as finished, or the button stays disabled.
struct AppDatabaseUpdaterTaskCoordinatorTests {
    @Test func discardedQueueEntriesReportFinishing() async throws {
        let coordinator = AppDatabaseUpdater.TaskCoordinator()
        let finished = FinishedServers()
        let observer = NotificationCenter.default.addObserver(
            forName: .appDatabaseUpdaterDidFinishServer,
            object: nil,
            queue: nil
        ) { notification in
            if let id = notification.userInfo?[AppDatabaseUpdaterUserInfo.serverIdentifierKey] as? String {
                finished.append(id)
            }
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        let blocker = Blocker()
        await coordinator.enqueueUpdate(serverId: "running", forceUpdate: true, showProgress: false) {
            await blocker.wait()
        }
        await coordinator.enqueueUpdate(serverId: "waiting", forceUpdate: true, showProgress: false) {}

        await coordinator.cancelAllTasks()
        await blocker.release()

        #expect(finished.ids == ["waiting"])
    }

    /// A forced, progress-showing request for a server that already has quiet work queued upgrades
    /// that entry instead of queueing a second run; a repeat of the same request changes nothing.
    @Test func duplicateRequestUpgradesTheQueuedEntry() async throws {
        let coordinator = AppDatabaseUpdater.TaskCoordinator()
        let blocker = Blocker()
        let runs = FinishedServers()
        await coordinator.enqueueUpdate(serverId: "server", forceUpdate: false, showProgress: false) {
            runs.append("first")
            await blocker.wait()
        }
        #expect(await !coordinator.effectiveForce(for: "server"))
        #expect(await !coordinator.effectiveShowProgress(for: "server"))

        await coordinator.enqueueUpdate(serverId: "server", forceUpdate: true, showProgress: true) {
            runs.append("second")
        }
        #expect(await coordinator.effectiveForce(for: "server"))
        #expect(await coordinator.effectiveShowProgress(for: "server"))

        await coordinator.enqueueUpdate(serverId: "server", forceUpdate: true, showProgress: true) {
            runs.append("third")
        }
        #expect(await coordinator.effectiveForce(for: "server"))

        await blocker.release()
        await coordinator.cancelAllTasks()
        #expect(!runs.ids.contains("second"))
        #expect(!runs.ids.contains("third"))
    }

    /// Cancelling the queue cancels the update task that is currently running for a server.
    @Test func cancellingTheQueueCancelsRunningTasks() async throws {
        let coordinator = AppDatabaseUpdater.TaskCoordinator()
        let blocker = Blocker()
        let running = Task { await blocker.wait() }
        await coordinator.setTask(running, for: "server")

        await coordinator.cancelAllTasks()

        #expect(running.isCancelled)
        await blocker.release()
        await running.value
    }
}

private final class FinishedServers: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String] = []

    var ids: [String] {
        lock.lock()
        defer { lock.unlock() }
        return storage
    }

    func append(_ id: String) {
        lock.lock()
        storage.append(id)
        lock.unlock()
    }
}

/// Holds the first queued task open so the second one is still waiting when the queue is cancelled.
private actor Blocker {
    private var continuation: CheckedContinuation<Void, Never>?
    private var released = false

    func wait() async {
        guard !released else { return }
        await withCheckedContinuation { continuation = $0 }
    }

    func release() {
        released = true
        continuation?.resume()
        continuation = nil
    }
}
