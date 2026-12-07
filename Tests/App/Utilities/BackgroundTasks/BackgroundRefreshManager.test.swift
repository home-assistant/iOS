import BackgroundTasks
import CoreLocation
import Foundation
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// The background app refresh: what is handed to `BGTaskScheduler`, and how the launched task does
/// its update and reports completion. `.sharedState` because the update continues on PromiseKit's
/// main queue callbacks, which read the global `Current` rather than an isolated one.
@MainActor
@Suite(.sharedState)
struct BackgroundRefreshManagerTests {
    private final class FakeScheduler: BackgroundTaskScheduling {
        var registrations: [(identifier: String, queue: DispatchQueue?)] = []
        var launchHandlers: [(BackgroundRefreshTask) -> Void] = []
        var submitted: [BGTaskRequest] = []
        var submitError: Error?

        func registerRefresh(
            forTaskWithIdentifier identifier: String,
            using queue: DispatchQueue?,
            launchHandler: @escaping (BackgroundRefreshTask) -> Void
        ) -> Bool {
            registrations.append((identifier, queue))
            launchHandlers.append(launchHandler)
            return true
        }

        func submit(_ taskRequest: BGTaskRequest) throws {
            submitted.append(taskRequest)
            if let submitError {
                throw submitError
            }
        }
    }

    private final class FakeTask: BackgroundRefreshTask {
        var expirationHandler: (() -> Void)?
        var completions: [Bool] = []

        func setTaskCompleted(success: Bool) {
            completions.append(success)
        }
    }

    private struct LocationFailed: Error {}

    /// Records the updates the refresh asks a server for, without sending anything.
    private final class RecordingAPI: HomeAssistantAPI {
        var submittedLocations: [(trigger: LocationUpdateTrigger, location: CLLocation?)] = []
        var sensorUpdates: [LocationUpdateTrigger] = []

        override func SubmitLocation(
            updateType: LocationUpdateTrigger,
            location reportedLocation: CLLocation?,
            rawLocation: CLLocation? = nil,
            zone: AppZone?
        ) -> Promise<Void> {
            submittedLocations.append((updateType, reportedLocation))
            return .value(())
        }

        override func UpdateSensors(trigger: LocationUpdateTrigger, location: CLLocation? = nil) -> Promise<Void> {
            sensorUpdates.append(trigger)
            return .value(())
        }
    }

    private let now = Date(timeIntervalSince1970: 1_700_000_000)
    private let events = MockClientEventStore(addEventAction: { _ in })

    @discardableResult
    private func installEnvironment(permission: CLAuthorizationStatus) -> RecordingAPI {
        let prefs = UserDefaults(suiteName: "BackgroundRefreshManagerTests")!
        prefs.removePersistentDomain(forName: "BackgroundRefreshManagerTests")
        Current.settingsStore = SettingsStore(prefs: prefs)
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let server = servers.add(identifier: .init(rawValue: "background-refresh"), serverInfo: info)
        Current.servers = servers
        let api = RecordingAPI(server: server)
        Current.cachedApis = [server.identifier: api]
        Current.clientEventStore = events
        let now = now
        Current.date = { now }
        Current.location.permissionStatus = { permission }
        return api
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        let deadline = Date().addingTimeInterval(30)
        while !condition(), Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test func registerHandsTheRefreshTaskToTheSchedulerOnTheMainQueue() {
        let scheduler = FakeScheduler()

        BackgroundRefreshManager.register(scheduler: scheduler)

        #expect(scheduler.registrations.count == 1)
        #expect(scheduler.registrations.first?.identifier == "io.robbie.homeassistant.backgroundfetch")
        #expect(scheduler.registrations.first?.queue === DispatchQueue.main)
    }

    /// The registered handler runs the refresh, and schedules the next one with the same scheduler.
    @Test func theLaunchHandlerRefreshesAndReschedulesWithItsScheduler() async throws {
        let api = installEnvironment(permission: .denied)
        let scheduler = FakeScheduler()
        BackgroundRefreshManager.register(scheduler: scheduler)
        let launch = try #require(scheduler.launchHandlers.first)
        let task = FakeTask()

        launch(task)
        try await waitUntil { !task.completions.isEmpty }

        #expect(task.completions == [true])
        #expect(api.sensorUpdates == [.BackgroundFetch])
        #expect(scheduler.submitted.map(\.identifier) == [BackgroundRefreshManager.taskIdentifier])
    }

    @Test func scheduleSubmitsAnAppRefreshFifteenMinutesOut() throws {
        installEnvironment(permission: .denied)
        let scheduler = FakeScheduler()

        BackgroundRefreshManager.scheduleAppRefresh(scheduler: scheduler)

        let request = try #require(scheduler.submitted.first as? BGAppRefreshTaskRequest)
        #expect(scheduler.submitted.count == 1)
        #expect(request.identifier == BackgroundRefreshManager.taskIdentifier)
        #expect(request.earliestBeginDate == now.addingTimeInterval(15 * 60))
    }

    @Test(arguments: [
        BGTaskScheduler.Error(.unavailable) as Error,
        BGTaskScheduler.Error(.tooManyPendingTaskRequests) as Error,
        LocationFailed() as Error,
    ])
    func aRefusedScheduleIsAbsorbed(error: Error) {
        installEnvironment(permission: .denied)
        let scheduler = FakeScheduler()
        scheduler.submitError = error

        BackgroundRefreshManager.scheduleAppRefresh(scheduler: scheduler)

        #expect(scheduler.submitted.count == 1)
    }

    @Test func withoutLocationTheRefreshUpdatesSensorsAndCompletes() async throws {
        let api = installEnvironment(permission: .denied)
        var locationRequests = 0
        Current.location.oneShotLocation = { _, _ in
            locationRequests += 1
            return .init(error: LocationFailed())
        }
        let scheduler = FakeScheduler()
        let task = FakeTask()

        BackgroundRefreshManager.handleAppRefresh(task: task, scheduler: scheduler)
        try await waitUntil { !task.completions.isEmpty }

        #expect(task.completions == [true])
        #expect(locationRequests == 0)
        #expect(api.sensorUpdates == [.BackgroundFetch])
        #expect(api.submittedLocations.isEmpty)
        #expect(task.expirationHandler != nil)
        // The next refresh is scheduled before this one does its work.
        #expect(scheduler.submitted.count == 1)
        #expect(events.addedEvents.map(\.text) == ["Background fetch activated"])
        #expect(events.addedEvents.map(\.type) == [.backgroundOperation])
    }

    @Test func withLocationTheRefreshSubmitsAOneShotLocation() async throws {
        let api = installEnvironment(permission: .authorizedAlways)
        var triggers: [LocationUpdateTrigger] = []
        let location = CLLocation(latitude: 52.37, longitude: 4.89)
        Current.location.oneShotLocation = { trigger, _ in
            triggers.append(trigger)
            return .value(location)
        }
        let task = FakeTask()

        BackgroundRefreshManager.handleAppRefresh(task: task, scheduler: FakeScheduler())
        try await waitUntil { !task.completions.isEmpty }

        #expect(task.completions == [true])
        #expect(triggers == [.BackgroundFetch])
        #expect(api.submittedLocations.map(\.trigger) == [.BackgroundFetch])
        #expect(api.submittedLocations.first?.location === location)
        #expect(api.sensorUpdates.isEmpty)
    }

    @Test func aFailedLocationCompletesUnsuccessfully() async throws {
        installEnvironment(permission: .authorizedAlways)
        Current.location.oneShotLocation = { _, _ in .init(error: LocationFailed()) }
        let task = FakeTask()

        BackgroundRefreshManager.handleAppRefresh(task: task, scheduler: FakeScheduler())
        try await waitUntil { !task.completions.isEmpty }

        #expect(task.completions == [false])
    }

    @Test func expiryCompletesOnceEvenIfTheUpdateFinishesLater() async throws {
        installEnvironment(permission: .authorizedAlways)
        let (pending, seal) = Promise<CLLocation>.pending()
        Current.location.oneShotLocation = { _, _ in pending }
        let task = FakeTask()

        BackgroundRefreshManager.handleAppRefresh(task: task, scheduler: FakeScheduler())
        let expire = try #require(task.expirationHandler)
        expire()
        try await waitUntil { !task.completions.isEmpty }
        #expect(task.completions == [false])

        seal.fulfill(CLLocation(latitude: 52.37, longitude: 4.89))
        // The late success reaches the completion guard through a few main queue hops (each
        // PromiseKit step, then the guard itself); queue behind all of them before checking.
        for _ in 0 ..< 10 {
            await withCheckedContinuation { continuation in
                DispatchQueue.main.async { continuation.resume() }
            }
        }
        #expect(task.completions == [false])
    }
}
