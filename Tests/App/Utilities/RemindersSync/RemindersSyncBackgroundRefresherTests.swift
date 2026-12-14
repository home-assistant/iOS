import BackgroundTasks
import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The background refresh request follows the sync settings: it is submitted for the chosen
/// interval while there is something to sync, and cancelled when refreshing is off or nothing is
/// configured. A scheduler that refuses the request is logged, not fatal.
///
/// `.sharedState`: the settings live in the app-group defaults and the pairings in
/// `Current.database`; both are swapped globally, as is the clock.
@Suite(.sharedState)
struct RemindersSyncBackgroundRefresherTests {
    private static let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func withSettings(
        backgroundInterval: TimeInterval,
        pairings: Int,
        _ body: () throws -> Void
    ) async throws {
        let previousSettings = RemindersSyncSettings.current
        let previousDate = Current.date
        var settings = RemindersSyncSettings()
        settings.backgroundRefreshInterval = backgroundInterval
        settings.save()
        Current.date = { Self.now }
        defer {
            previousSettings.save()
            Current.date = previousDate
        }
        try await SettingsTestDatabase.with({ db in
            for index in 0 ..< pairings {
                try RemindersSyncConfig(
                    id: "config-\(index)",
                    serverId: "server",
                    todoEntityId: "todo.list",
                    todoEntityName: "List",
                    reminderListId: "list-\(index)",
                    reminderListName: "Groceries",
                    direction: .bothWays
                ).insert(db)
            }
        }) { _ in
            try body()
        }
    }

    @Test func aConfiguredPairingIsRefreshedAtTheChosenInterval() async throws {
        let scheduler = RecordingRefreshScheduler()
        try await withSettings(backgroundInterval: 3600, pairings: 1) {
            RemindersSyncBackgroundRefresher.schedule(scheduler: scheduler)
        }

        let request = try #require(scheduler.submitted.first as? BGAppRefreshTaskRequest)
        #expect(scheduler.submitted.count == 1)
        #expect(request.identifier == RemindersSyncBackgroundRefresher.taskIdentifier)
        #expect(request.earliestBeginDate == Self.now.addingTimeInterval(3600))
        #expect(scheduler.cancelled.isEmpty)
    }

    @Test(arguments: [(0.0, 1), (3600.0, 0)])
    func theRequestIsCancelledWithNothingToRefresh(interval: TimeInterval, pairings: Int) async throws {
        let scheduler = RecordingRefreshScheduler()
        try await withSettings(backgroundInterval: interval, pairings: pairings) {
            RemindersSyncBackgroundRefresher.schedule(scheduler: scheduler)
        }

        #expect(scheduler.submitted.isEmpty)
        #expect(scheduler.cancelled == [RemindersSyncBackgroundRefresher.taskIdentifier])
    }

    /// Background refresh being unavailable, or any other refusal, leaves the request unscheduled
    /// without failing the caller.
    @Test(arguments: [
        BGTaskScheduler.Error(.unavailable) as Error,
        NSError(domain: "test", code: 1) as Error,
    ])
    func aRefusedRequestIsNotFatal(_ error: Error) async throws {
        let scheduler = RecordingRefreshScheduler()
        scheduler.submitError = error
        try await withSettings(backgroundInterval: 3600, pairings: 2) {
            RemindersSyncBackgroundRefresher.schedule(scheduler: scheduler)
        }

        #expect(scheduler.submitted.count == 1)
        #expect(scheduler.cancelled.isEmpty)
    }
}
