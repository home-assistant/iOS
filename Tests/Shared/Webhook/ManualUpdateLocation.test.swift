import CoreLocation
import Foundation
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// What `manuallyUpdate` sends once location may be used: a fresh fix to every server, or just the
/// sensors when no fix can be had.
@Suite(.sharedState)
struct ManualUpdateLocationTests {
    private struct Unexpected: Error {}

    private final class RecordingAPI: HomeAssistantAPI {
        private(set) var submitted: [LocationUpdateTrigger] = []
        private(set) var updatedSensors: [LocationUpdateTrigger] = []

        override func SubmitLocation(
            updateType: LocationUpdateTrigger,
            location reportedLocation: CLLocation?,
            rawLocation: CLLocation? = nil,
            zone: AppZone?
        ) -> Promise<Void> {
            submitted.append(updateType)
            return .value(())
        }

        override func UpdateSensors(trigger: LocationUpdateTrigger, location: CLLocation? = nil) -> Promise<Void> {
            updatedSensors.append(trigger)
            return .value(())
        }
    }

    /// Lets `manuallyUpdate` chains other suites started, and did not wait for, run out before this
    /// test installs its servers: they hop to a global queue and back to the main queue, and would
    /// otherwise report to the recording API too.
    private func settlePendingUpdates() async {
        for _ in 0 ..< 5 {
            await withCheckedContinuation { continuation in
                DispatchQueue.global(qos: .userInitiated).async {
                    DispatchQueue.main.async { continuation.resume() }
                }
            }
        }
    }

    private func withAPI(oneShot: @escaping () -> Promise<CLLocation>) async -> RecordingAPI {
        await settlePendingUpdates()
        let locationManager = MockLocationManager()
        locationManager.mockAccuracyAuthorization = .fullAccuracy
        Current.locationManager = locationManager
        Current.location.permissionStatus = { .authorizedAlways }
        Current.location.oneShotLocation = { _, _ in oneShot() }

        let servers = FakeServerManager(initial: 0)
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let server = servers.add(identifier: "manual-update", serverInfo: info)
        let api = RecordingAPI(server: server)
        Current.servers = servers
        Current.cachedApis = [server.identifier: api]
        return api
    }

    @Test func aFreshFixIsSubmittedToEveryServer() async throws {
        let api = await withAPI { .value(CLLocation(latitude: 52.37, longitude: 4.89)) }

        try await HomeAssistantAPI.manuallyUpdate(applicationState: .active, type: .userRequested).asyncValue()

        #expect(api.submitted == [.Manual])
        #expect(api.updatedSensors.isEmpty)
    }

    @Test func withoutAFixOnlyTheSensorsAreSent() async throws {
        let api = await withAPI { Promise(error: CLError(.locationUnknown)) }

        try await HomeAssistantAPI.manuallyUpdate(applicationState: .active, type: .appOpened).asyncValue()

        #expect(api.submitted.isEmpty)
        #expect(api.updatedSensors == [.Launch])
    }

    @Test func anyOtherFailureFailsTheUpdate() async {
        let api = await withAPI { Promise(error: Unexpected()) }

        await #expect(throws: Unexpected.self) {
            try await HomeAssistantAPI.manuallyUpdate(applicationState: .active, type: .programmatic).asyncValue()
        }
        #expect(api.updatedSensors.isEmpty)
    }
}
