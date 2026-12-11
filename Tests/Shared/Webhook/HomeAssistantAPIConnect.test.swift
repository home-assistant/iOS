import CoreLocation
import Foundation
import HAKit
import HAKit_Mocks
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// `Connect(reason:)` as the app runs it (not an extension): it updates the registration, registers
/// again only when the integration is gone, then refreshes the config, models and sensors. Each step
/// that would reach the server is answered by the subclass below. The flow runs on PromiseKit's main
/// queue callbacks, which read the global `Current`, so the suite runs as shared state.
@Suite(.sharedState)
struct HomeAssistantAPIConnectTests {
    private struct Unrelated: Error {}

    private final class ConnectingAPI: HomeAssistantAPI {
        var updateRegistrationError: Error?
        private(set) var steps: [String] = []

        override func updateRegistration() -> Promise<MobileAppRegistrationResponse> {
            steps.append("updateRegistration")
            if let updateRegistrationError {
                return Promise(error: updateRegistrationError)
            }
            return .value(MobileAppRegistrationResponse(JSON: [:])!)
        }

        override func register(deviceName: String? = nil) -> Promise<Void> {
            steps.append("register")
            return .value(())
        }

        override func getConfig(overrideURL: URL? = nil) -> Promise<Void> {
            steps.append("getConfig")
            return .value(())
        }

        override func registerSensorsIfAppVersionChanged() -> Promise<Void> {
            steps.append("registerSensors")
            return .value(())
        }

        override func UpdateSensors(trigger: LocationUpdateTrigger, location: CLLocation? = nil) -> Promise<Void> {
            // Sensor signals from elsewhere in the process also reach every API; only the connect's own
            // update is part of the flow under test.
            if trigger != .Signaled {
                steps.append("updateSensors(\(trigger.rawValue))")
            }
            return .value(())
        }
    }

    private final class FetchingModelManager: LegacyModelManager {
        private(set) var fetchedServers: [Identifier<Server>] = []

        override func fetch(
            definitions: [FetchDefinition] = FetchDefinition.defaults,
            apis: [HomeAssistantAPI] = Current.apis
        ) -> Promise<Void> {
            fetchedServers += apis.map(\.server.identifier)
            return .value(())
        }
    }

    private final class Events: @unchecked Sendable {
        private let lock = NSLock()
        private var texts: [String] = []

        func add(_ event: ClientEvent) {
            lock.lock()
            texts.append(event.text)
            lock.unlock()
        }

        var all: [String] {
            lock.lock()
            defer { lock.unlock() }
            return texts
        }
    }

    private func connect(
        reason: HomeAssistantAPI.ConnectReason = .warm,
        updateRegistrationError: Error?,
        prepare: (Server) -> Void = { _ in }
    ) async -> (api: ConnectingAPI, models: FetchingModelManager, events: Events, result: Swift.Result<Void, Error>) {
        let events = Events()
        let models = FetchingModelManager()
        Current.isAppExtension = false
        // Registration ownership is never another device's on the Mac, which keeps it out of the way.
        Current.isCatalyst = true
        Current.clientEventStore = MockClientEventStore(onAddEvent: events.add)
        Current.modelManager = models

        let api = ConnectingAPI(server: .fake())
        prepare(api.server)
        api.connection = HAMockConnection()
        api.updateRegistrationError = updateRegistrationError

        let result: Swift.Result<Void, Error>
        do {
            try await api.Connect(reason: reason).asyncValue()
            result = .success(())
        } catch {
            result = .failure(error)
        }
        return (api, models, events, result)
    }

    @Test func aMissingIntegrationIsRegisteredAgainBeforeRefreshing() async throws {
        let connected = Events()
        let observer = NotificationCenter.default.addObserver(
            forName: HomeAssistantAPI.didConnectNotification,
            object: nil,
            queue: nil
        ) { _ in connected.add(ClientEvent(text: "connected", type: .networkRequest)) }
        defer { NotificationCenter.default.removeObserver(observer) }

        let outcome = await connect(updateRegistrationError: WebhookError.unacceptableStatusCode(404))

        try outcome.result.get()
        #expect(outcome.api.steps == [
            "updateRegistration",
            "register",
            "getConfig",
            "registerSensors",
            "updateSensors(\(LocationUpdateTrigger.Launch.rawValue))",
        ])
        #expect(outcome.models.fetchedServers == [outcome.api.server.identifier])
        #expect(outcome.events.all == ["Integration is missing; registering."])
        #expect(connected.all.isEmpty == false)
    }

    @Test func aDeletedCloudhookIsRegisteredAgain() async throws {
        let outcome = await connect(updateRegistrationError: WebhookError.unacceptableStatusCode(410))
        try outcome.result.get()
        #expect(outcome.api.steps.prefix(2) == ["updateRegistration", "register"])
    }

    @Test func aPeriodicConnectReportsAPeriodicSensorUpdate() async throws {
        let outcome = await connect(reason: .periodic, updateRegistrationError: nil)
        try outcome.result.get()
        #expect(outcome.api.steps.first == "updateRegistration")
        #expect(outcome.api.steps.contains("register") == false)
        #expect(outcome.api.steps.last == "updateSensors(\(LocationUpdateTrigger.Periodic.rawValue))")
        #expect(outcome.events.all.isEmpty)
    }

    @Test func anotherDevicesRegistrationIsLeftAlone() async throws {
        let suiteName = "HomeAssistantAPIConnectTests.\(UUID().uuidString)"
        let prefs = try #require(UserDefaults(suiteName: suiteName))
        defer { prefs.removePersistentDomain(forName: suiteName) }

        let outcome = await connect(updateRegistrationError: nil) { server in
            Current.settingsStore = SettingsStore(prefs: prefs)
            prefs.set(true, forKey: RegistrationOwnership.earlierRegistrationsAdoptedKey)
            Current.isCatalyst = false
            Current.device.identifierForVendor = { "this-device" }
            let settings = Current.settingsStore
            settings.setRegistrationRecord(
                RegistrationRecord(current: RegistrationIdentity(
                    deviceID: settings.integrationDeviceID,
                    ownerVendorID: "other-device"
                )),
                for: server.identifier
            )
        }

        try outcome.result.get()
        #expect(outcome.api.steps.contains("updateRegistration") == false)
        #expect(outcome.api.steps.contains("register") == false)
        #expect(outcome.api.steps.first == "getConfig")
    }

    @Test func otherFailuresStopTheConnectWithoutRegistering() async {
        for error: Error in [
            WebhookError.unacceptableStatusCode(500),
            WebhookError.unregisteredIdentifier(handler: "x"),
            Unrelated(),
        ] {
            let outcome = await connect(updateRegistrationError: error)
            #expect(throws: (any Error).self) { try outcome.result.get() }
            #expect(outcome.api.steps == ["updateRegistration"])
            #expect(outcome.models.fetchedServers.isEmpty)
        }
    }
}
