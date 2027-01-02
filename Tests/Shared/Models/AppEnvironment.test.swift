import CoreBluetooth
import CoreMotion
import Foundation
@testable import Shared
import SharedTesting
import Testing
import XCGLogger

/// The parts of `AppEnvironment` that are wiring rather than behaviour of another type: the build
/// configuration, the task-local override, the reauthentication hook it installs into HANetworking,
/// and the defaults of its lazily created services.
@Suite(.isolatedEnvironment)
struct AppEnvironmentTests {
    @Test func configurationsDescribeThemselves() {
        #expect(AppConfiguration.fastlaneSnapshot.description == "fastlane")
        #expect(AppConfiguration.debug.description == "debug")
        #expect(AppConfiguration.release.description == "release")
    }

    /// Test builds are debug builds: they report the debug configuration and the APNs sandbox.
    @Test func aDebugBuildUsesTheSandbox() {
        #expect(Current.appConfiguration == .debug)
        #expect(Current.apnsEnvironment == "sandbox")
    }

    /// The end-to-end tests have the app hand its configuration on to its extensions, which are not
    /// launched with its arguments; nothing is stored unless they ask for it in their own configuration.
    @Test func theEndToEndConfigurationIsSharedWithExtensionsOnlyWhenAsked() throws {
        let argumentsName = "AppEnvironmentTests.arguments.\(UUID().uuidString)"
        let groupName = "AppEnvironmentTests.group.\(UUID().uuidString)"
        let arguments = try #require(UserDefaults(suiteName: argumentsName))
        let group = try #require(UserDefaults(suiteName: groupName))
        defer {
            arguments.removePersistentDomain(forName: argumentsName)
            group.removePersistentDomain(forName: groupName)
        }

        AppEnvironment.shareEndToEndConfiguration(from: arguments, in: group)
        #expect(group.object(forKey: AppEnvironment.fastlaneSnapshotKey) == nil)

        arguments.set(true, forKey: AppEnvironment.e2eShareConfigurationKey)
        AppEnvironment.shareEndToEndConfiguration(from: arguments, in: group)
        #expect(group.object(forKey: AppEnvironment.fastlaneSnapshotKey) == nil)

        arguments.set(true, forKey: AppEnvironment.fastlaneSnapshotKey)
        AppEnvironment.shareEndToEndConfiguration(from: arguments, in: group)
        #expect(group.bool(forKey: AppEnvironment.fastlaneSnapshotKey))
    }

    @Test func synchronousOverrideIsVisibleOnlyInsideTheOperation() {
        let override = AppEnvironment.makeIsolated()
        let outside = Current
        let seen = withCurrent(override) { Current }
        #expect(seen === override)
        #expect(Current === outside)
    }

    /// A server whose refresh token was rejected is logged out of: the event is recorded and
    /// onboarding is asked to sign the server in again.
    @Test func reauthenticationRequiredRecordsAndRestartsOnboarding() throws {
        var events: [ClientEvent] = []
        Current.clientEventStore = MockClientEventStore { events.append($0) }
        let observation = OnboardingStateObservation()
        let observer = RecordingOnboardingObserver()
        observation.register(observer: observer)
        Current.onboardingObservation = observation
        let server = Server.fake { info in
            // No usable URL, so there is no API connection to tear down.
            info.connection.set(address: nil, for: .external)
        }

        HANetworkingEnvironment.current.handleReauthenticationRequired(server, 401, "invalid_grant")

        let event = try #require(events.first)
        #expect(events.count == 1)
        #expect(event.type == .networkRequest)
        #expect(event.jsonPayload["error"]?.value as? String == "invalid_grant")
        #expect(observer.states == [.needed(.unauthenticated(server.identifier.rawValue, 401))])
    }

    /// Outside tests the app logs verbosely to the console (in debug builds) and to a rotating file
    /// named after the process in the app group's logs directory.
    @Test func theAppLoggerWritesToTheConsoleAndARotatingFile() throws {
        let logger = AppEnvironment.makeLogger(runningTests: false)
        let file = try #require(
            logger.destination(withIdentifier: "advancedLogger.fileDestination") as? AutoRotatingFileDestination
        )
        #expect(file.outputLevel == .verbose)
        #expect(file.writeToFileURL?.lastPathComponent == ProcessInfo.processInfo.processName + ".txt")
        #expect(file.writeToFileURL?.deletingLastPathComponent().lastPathComponent == "logs")
        #expect(logger.destinations.contains { $0 is ConsoleDestination })
    }

    /// Tests get a verbose logger of their own, with no file to write.
    @Test func testsLogVerboselyWithoutAFile() {
        let logger = AppEnvironment.makeLogger(runningTests: true)
        #expect(logger.outputLevel == .verbose)
        #expect(logger.destination(withIdentifier: "advancedLogger.fileDestination") == nil)
    }

    @Test func lazyServicesAreCreatedOnceAndKept() {
        let environment = Current
        #expect(environment.activeState === environment.activeState)
        #expect(environment.motionDetection === environment.motionDetection)
        #expect(environment.cameraStreamServer === environment.cameraStreamServer)
    }

    /// A logic-test process has neither an App Store nor a TestFlight receipt.
    @Test func aTestProcessIsNotATestFlightBuild() {
        #expect(!AppEnvironment.isTestFlightReceipt())
    }

    /// The motion, pedometer and barometer wrappers read the system's authorization, which a test
    /// process never has.
    @Test func motionSensorsAreNotAuthorizedInTests() {
        #expect(Current.motion.isAuthorized() == (CMMotionActivityManager.authorizationStatus() == .authorized))
        #expect(Current.pedometer.isAuthorized() == (CMPedometer.authorizationStatus() == .authorized))
        #expect(Current.barometer.isAuthorized() == (CMAltimeter.authorizationStatus() == .authorized))
        #expect(!Current.motion.isAuthorized())
    }

    @Test func bluetoothPermissionMirrorsTheSystem() {
        #expect(Current.bluetoothPermissionStatus == CBCentralManager.authorization)
    }
}
