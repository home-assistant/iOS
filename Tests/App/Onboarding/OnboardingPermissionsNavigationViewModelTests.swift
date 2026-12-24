import CoreLocation
import Foundation
@testable import HomeAssistant
import Shared
import SharedTesting
import Testing

// MARK: - Test Fixtures

/// `.isolatedEnvironment` with an empty server registry: the flow asks for privacy choices instead of the
/// location permission when the registry holds another server, and suites running alongside this one
/// put servers in the process-wide registry.
@Suite("OnboardingPermissionsNavigationViewModel Tests", .isolatedEnvironment { $0.servers = FakeServerManager() })
struct OnboardingPermissionsNavigationViewModelTests {
    // MARK: - Initialization Tests

    @Test("Initialization with default steps")
    func initializationWithDefaultSteps() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == OnboardingPermissionsNavigationViewModel.StepID.default)
        #expect(viewModel.currentStepIndex == 0)
        #expect(viewModel.locationPermissionContext == .notRequested)
        #expect(viewModel.currentStep == .disclaimer)
    }

    @Test("Initialization with remote connection setup skips local network configuration")
    func initializationWithRemoteConnectionSetup() async throws {
        // Fixture has an HTTPS external URL and an HTTP internal URL, so the local
        // network configuration steps are not needed
        let server = OnboardingTestServers.withRemoteConnection
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == [.location, .completion])
        #expect(viewModel.currentStep == .location)
    }

    @Test("Initialization with HTTPS-only URLs skips local access and home network steps")
    func initializationWithHTTPSOnlyURLsSkipsLocalAccessAndHomeNetworkSteps() async throws {
        let server = Self.makeServer(
            identifier: "https-only",
            externalURL: URL(string: "https://external.example.com")!,
            internalURL: URL(string: "https://internal.example.com")!
        )
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == [.location, .completion])
        #expect(viewModel.steps.contains(.localAccess) == false)
        #expect(viewModel.steps.contains(.homeNetwork) == false)
        #expect(viewModel.currentStep == .location)
        #expect(server.info.connection.connectionAccessSecurityLevel == .mostSecure)
    }

    @Test("Initialization with HTTPS-only internal URL and no remote connection skips local network configuration")
    func initializationWithHTTPSOnlyInternalURLSkipsLocalNetworkConfiguration() async throws {
        let server = Self.makeServer(
            identifier: "https-only-internal",
            externalURL: nil,
            internalURL: URL(string: "https://internal.example.com")!
        )
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == [.disclaimer, .location, .completion])
        #expect(viewModel.steps.contains(.localAccess) == false)
        #expect(viewModel.steps.contains(.homeNetwork) == false)
    }

    @Test("Initialization with HTTP-only URLs keeps local network configuration steps")
    func initializationWithHTTPOnlyURLsKeepsLocalNetworkConfigurationSteps() async throws {
        let server = Self.makeServer(
            identifier: "http-only",
            externalURL: nil,
            internalURL: URL(string: "http://internal.example.com")!
        )
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == OnboardingPermissionsNavigationViewModel.StepID.default)
    }

    @Test("Initialization clears internal URL override when local network configuration is skipped")
    func initializationClearsInternalURLOverrideWhenLocalNetworkConfigurationIsSkipped() async throws {
        let server = Self.makeServer(
            identifier: "override-cleared",
            externalURL: URL(string: "https://external.example.com")!,
            internalURL: URL(string: "http://internal.example.com")!
        )
        server.update { info in
            info.connection.overrideActiveURLType = .internal
        }

        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps.contains(.homeNetwork) == false)
        #expect(server.info.connection.overrideActiveURLType == nil)
        #expect(server.info.connection.connectionAccessSecurityLevel == .mostSecure)
    }

    @Test("Initialization keeps a previously selected security level when local network configuration is skipped")
    func initializationKeepsPreviouslySelectedSecurityLevelWhenLocalNetworkConfigurationIsSkipped() async throws {
        let server = Self.makeServer(
            identifier: "level-already-decided",
            externalURL: URL(string: "https://external.example.com")!,
            internalURL: URL(string: "http://internal.example.com")!
        )
        server.update { info in
            info.connection.connectionAccessSecurityLevel = .lessSecure
        }

        _ = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
    }

    private static func makeServer(identifier: String, externalURL: URL?, internalURL: URL?) -> Server {
        var info = ServerInfo(
            name: "HTTPS Only Server",
            connection: .init(
                externalURL: externalURL,
                internalURL: internalURL,
                cloudhookURL: nil,
                remoteUIURL: nil,
                webhookID: "webhook-id",
                webhookSecret: nil,
                internalSSIDs: nil,
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(exceptions: []),
                connectionAccessSecurityLevel: .undefined
            ),
            token: .init(
                accessToken: "access-token",
                refreshToken: "refresh-token",
                expiration: Date()
            ),
            version: "2026.1.0"
        )
        return Server(identifier: .init(rawValue: identifier), getter: {
            info
        }, setter: { newInfo in
            info = newInfo
            return true
        })
    }

    @Test("Initialization with custom steps")
    func initializationWithCustomSteps() async throws {
        let server = OnboardingTestServers.standard
        let customSteps: [OnboardingPermissionsNavigationViewModel.StepID] = [.location, .completion]
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: customSteps
        )

        #expect(viewModel.steps == customSteps)
        #expect(viewModel.currentStep == .location)
    }

    // MARK: - Step Management Tests

    @Test("Current step returns correct step")
    func currentStepReturnsCorrectStep() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.currentStep == .disclaimer)

        viewModel.navigateToStep(at: 1)
        #expect(viewModel.currentStep == .location)

        viewModel.navigateToStep(at: 2)
        #expect(viewModel.currentStep == .localAccess)
    }

    @Test("Current step handles out of bounds index")
    func currentStepHandlesOutOfBoundsIndex() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        // Test the computed property behavior when currentStepIndex is out of bounds
        // We need to manually set currentStepIndex since navigateToStep has bounds checking
        viewModel.currentStepIndex = 999 // Directly set out of bounds index
        #expect(viewModel.currentStep == .completion)

        // Also test that navigateToStep prevents out of bounds navigation
        let originalIndex = 0
        viewModel.currentStepIndex = originalIndex
        viewModel.navigateToStep(at: 999) // Should not change currentStepIndex
        #expect(viewModel.currentStepIndex == originalIndex)
    }

    // MARK: - Navigation Tests

    @Test("Navigate to step by index")
    func navigateToStepByIndex() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.navigateToStep(at: 2)
        #expect(viewModel.currentStepIndex == 2)
        #expect(viewModel.currentStep == .localAccess)
    }

    @Test("Navigate to step by index with bounds checking")
    func navigateToStepByIndexWithBoundsChecking() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)
        let initialIndex = viewModel.currentStepIndex

        // Test negative index
        viewModel.navigateToStep(at: -1)
        #expect(viewModel.currentStepIndex == initialIndex) // Should not change

        // Test index too high
        viewModel.navigateToStep(at: 999)
        #expect(viewModel.currentStepIndex == initialIndex) // Should not change
    }

    @Test("Navigate to step by identifier")
    func navigateToStepByIdentifier() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.navigateToStep(.location)
        #expect(viewModel.currentStep == .location)
        #expect(viewModel.currentStepIndex == 1)

        viewModel.navigateToStep(.completion)
        #expect(viewModel.currentStep == .completion)
        #expect(viewModel.currentStepIndex == 4)
    }

    @Test("Navigate to step by non-existent identifier")
    func navigateToStepByNonExistentIdentifier() async throws {
        let server = OnboardingTestServers.standard
        let customSteps: [OnboardingPermissionsNavigationViewModel.StepID] = [.location, .completion]
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: customSteps
        )
        let initialIndex = viewModel.currentStepIndex

        viewModel.navigateToStep(.disclaimer) // Not in custom steps
        #expect(viewModel.currentStepIndex == initialIndex) // Should not change
    }

    @Test("Next step navigation")
    func nextStepNavigation() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.currentStepIndex == 0)

        viewModel.nextStep()
        #expect(viewModel.currentStepIndex == 1)
        #expect(viewModel.currentStep == .location)

        viewModel.nextStep()
        #expect(viewModel.currentStepIndex == 2)
        #expect(viewModel.currentStep == .localAccess)
    }

    // MARK: - Back Navigation Tests

    @Test("Previous step goes from home network back to local access")
    func previousStepFromHomeNetworkToLocalAccess() async throws {
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: OnboardingTestServers.standard,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.homeNetwork)

        #expect(viewModel.canGoBack)
        viewModel.previousStep()

        #expect(viewModel.currentStep == .localAccess)
    }

    /// Picks the most secure option the way the location permission grant answers it.
    private static func chooseMostSecure(_ viewModel: OnboardingPermissionsNavigationViewModel) {
        viewModel.locationPermissionContext = .secureLocalConnection
        let manager = MockCLLocationManager()
        manager.authorizationStatus = .authorizedWhenInUse
        viewModel.locationManagerDidChangeAuthorization(manager)
    }

    private static func makeLocalOnlyServer(
        identifier: String,
        securityLevel: ConnectionSecurityLevel
    ) -> Server {
        let server = makeServer(
            identifier: identifier,
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123")
        )
        server.update { info in
            info.connection.connectionAccessSecurityLevel = securityLevel
        }
        return server
    }

    @Test("Going back undoes the most secure choice", arguments: [
        ConnectionSecurityLevel.undefined,
        ConnectionSecurityLevel.lessSecure,
    ])
    func previousStepRestoresSecurityLevel(original: ConnectionSecurityLevel) async throws {
        let server = Self.makeLocalOnlyServer(identifier: "going-back", securityLevel: original)
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.localAccess)

        Self.chooseMostSecure(viewModel)
        #expect(viewModel.currentStep == .homeNetwork)
        #expect(server.info.connection.connectionAccessSecurityLevel == .mostSecure)

        viewModel.previousStep()

        #expect(viewModel.currentStep == .localAccess)
        #expect(server.info.connection.connectionAccessSecurityLevel == original)
        #expect(viewModel.locationPermissionContext == .notRequested)
    }

    @Test("Going back a second time still restores the level from before the first choice")
    func previousStepTwiceRestoresOriginalLevel() async throws {
        let server = Self.makeLocalOnlyServer(identifier: "back-twice", securityLevel: .lessSecure)
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.localAccess)

        Self.chooseMostSecure(viewModel)
        viewModel.previousStep()
        Self.chooseMostSecure(viewModel)
        viewModel.previousStep()

        #expect(viewModel.currentStep == .localAccess)
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
    }

    @Test("After going back, the less secure choice completes the flow")
    func previousStepThenLessSecureCompletes() async throws {
        let server = Self.makeLocalOnlyServer(identifier: "back-less-secure", securityLevel: .undefined)
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.localAccess)
        Self.chooseMostSecure(viewModel)
        viewModel.previousStep()

        // Picking less secure moves on whatever the permission answer is; a refusal is the simplest one to drive.
        viewModel.locationPermissionContext = .lessSecureLocalConnection
        let manager = MockCLLocationManager()
        manager.authorizationStatus = .denied
        viewModel.locationManagerDidChangeAuthorization(manager)

        #expect(viewModel.currentStep == .completion)
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
    }

    @Test("A location grant arriving after going back does not move the flow on")
    func lateGrantAfterGoingBackStays() async throws {
        let server = Self.makeLocalOnlyServer(identifier: "late-grant", securityLevel: .undefined)
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.localAccess)
        Self.chooseMostSecure(viewModel)
        viewModel.previousStep()

        let manager = MockCLLocationManager()
        manager.authorizationStatus = .authorizedWhenInUse
        viewModel.locationManagerDidChangeAuthorization(manager)

        #expect(viewModel.currentStep == .localAccess)
        #expect(server.info.connection.connectionAccessSecurityLevel == .undefined)
    }

    @Test("A home network save that lands after going back does not move the flow on")
    @MainActor
    func lateHomeNetworkSaveAfterGoingBackDoesNotMoveOn() async throws {
        let server = Self.makeServer(
            identifier: "late-save",
            externalURL: nil,
            internalURL: URL(string: "http://homeassistant.invalid:8123")
        )
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.homeNetwork)

        viewModel.saveHomeNetwork(.init(networkName: "Home", hardwareAddress: nil))
        viewModel.previousStep()
        // Let the queued success callback run.
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }

        #expect(viewModel.currentStep == .localAccess)
        #expect(viewModel.storedSSIDSuccessfully == false)
    }

    @Test("Going back after a home network save succeeded clears the success")
    @MainActor
    func goingBackAfterSaveSuccessClearsIt() async throws {
        let server = Self.makeLocalOnlyServer(identifier: "save-then-back", securityLevel: .undefined)
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.default
        )
        viewModel.navigateToStep(.homeNetwork)

        viewModel.saveHomeNetwork(.init(networkName: "Home", hardwareAddress: nil))
        // Let the queued success callback run before going back.
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
        #expect(viewModel.storedSSIDSuccessfully)

        viewModel.previousStep()

        #expect(viewModel.currentStep == .localAccess)
        #expect(viewModel.storedSSIDSuccessfully == false)
    }

    @Test("Back is only offered on the home network step, in every flow shape", arguments: [
        OnboardingPermissionsNavigationViewModel.StepID.default,
        OnboardingPermissionsNavigationViewModel.StepID.remoteConnectionCompatible,
        [.disclaimer, .privacy, .localAccess, .homeNetwork, .completion],
        [.location, .completion],
        OnboardingPermissionsNavigationViewModel.StepID.updateLocationPermission,
        OnboardingPermissionsNavigationViewModel.StepID.updateLocalAccessSecurityLevelPreference,
        [.localAccess, .updatePreferencesSuccess],
    ])
    func canGoBackOnlyOnHomeNetwork(steps: [OnboardingPermissionsNavigationViewModel.StepID]) async throws {
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: OnboardingTestServers.standard,
            steps: steps
        )

        for (index, step) in steps.enumerated() {
            viewModel.navigateToStep(at: index)
            #expect(viewModel.canGoBack == (step == .homeNetwork), "\(step)")
            viewModel.previousStep()
            #expect(viewModel.currentStep == (step == .homeNetwork ? .localAccess : step), "\(step)")
        }
    }

    @Test("Back is not offered on a home network step without the local access choice before it")
    func canGoBackNeedsLocalAccessBefore() async throws {
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: OnboardingTestServers.standard,
            steps: [.homeNetwork, .completion]
        )

        #expect(viewModel.canGoBack == false)
        viewModel.previousStep()
        #expect(viewModel.currentStep == .homeNetwork)
    }

    // MARK: - Network SSID Tests

    @Test("Save Home Network")
    func saveHomeNetwork() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        let testSSID = "TestNetwork"
        viewModel.saveHomeNetwork(.init(networkName: testSSID, hardwareAddress: nil))

        #expect(server.info.connection.internalSSIDs == [testSSID])
    }

    // MARK: - Location Permission Context Tests

    @Test("Request location permission for Home Assistant sharing")
    func requestLocationPermissionForHomeAssistantSharing() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.requestLocationPermissionToShareWithHomeAssistant()
        #expect(viewModel.locationPermissionContext == .shareWithHomeAssistant)
    }

    @Test("Request location permission for secure local connection")
    func requestLocationPermissionForSecureLocalConnection() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.requestLocationPermissionForSecureLocalConnection()
        #expect(viewModel.locationPermissionContext == .secureLocalConnection)
    }

    @Test("Set less secure local connection")
    func setLessSecureLocalConnection() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.setLessSecureLocalConnection()
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
    }

    @Test("Set less secure local connection clears the internal URL override")
    func setLessSecureLocalConnectionClearsInternalURLOverride() async throws {
        let server = Self.makeServer(
            identifier: "less-secure-clears-override",
            externalURL: URL(string: "http://external.example.com")!,
            internalURL: URL(string: "http://internal.example.com")!
        )
        server.update { info in
            info.connection.overrideActiveURLType = .internal
        }

        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)
        #expect(viewModel.steps.contains(.homeNetwork))

        viewModel.setLessSecureLocalConnection()

        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
        #expect(server.info.connection.overrideActiveURLType == nil)
    }

    @Test("Request location permission for less secure local connection")
    func requestLocationPermissionForLessSecureLocalConnection() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.requestLocationPermissionForLessSecureLocalConnection()
        #expect(viewModel.locationPermissionContext == .lessSecureLocalConnection)
    }

    @Test("Disable location sensor")
    func disableLocationSensor() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        viewModel.disableLocationSensor()

        let locationPrivacy = server.info.setting(for: .locationPrivacy)
        #expect(locationPrivacy == .never)
    }

    // MARK: - StepID Tests

    @Test("StepID identifiable conformance")
    func stepIDIdentifiableConformance() async throws {
        let step = OnboardingPermissionsNavigationViewModel.StepID.disclaimer
        #expect(step.id == "disclaimer")
        #expect(step.id == step.rawValue)
    }

    @Test("StepID case iteration")
    func stepIDCaseIteration() async throws {
        let allCases = OnboardingPermissionsNavigationViewModel.StepID.allCases
        #expect(allCases.contains(.disclaimer))
        #expect(allCases.contains(.location))
        #expect(allCases.contains(.privacy))
        #expect(allCases.contains(.localAccess))
        #expect(allCases.contains(.homeNetwork))
        #expect(allCases.contains(.completion))
        #expect(allCases.contains(.updatePreferencesSuccess))
    }

    @Test("StepID static flow configurations")
    func stepIDStaticFlowConfigurations() async throws {
        let defaultFlow = OnboardingPermissionsNavigationViewModel.StepID.default
        #expect(defaultFlow == [.disclaimer, .location, .localAccess, .homeNetwork, .completion])

        let remoteCompatibleFlow = OnboardingPermissionsNavigationViewModel.StepID.remoteConnectionCompatible
        #expect(remoteCompatibleFlow == [.location, .localAccess, .homeNetwork, .completion])

        let updateLocalAccessFlow = OnboardingPermissionsNavigationViewModel.StepID
            .updateLocalAccessSecurityLevelPreference
        #expect(updateLocalAccessFlow == [.localAccess, .homeNetwork, .updatePreferencesSuccess])

        let updateLocationFlow = OnboardingPermissionsNavigationViewModel.StepID.updateLocationPermission
        #expect(updateLocationFlow == [.location, .localAccess, .homeNetwork, .updatePreferencesSuccess])
    }

    // MARK: - LocationPermissionContext Tests

    @Test("LocationPermissionContext enum cases")
    func locationPermissionContextEnumCases() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        // Test initial state
        #expect(viewModel.locationPermissionContext == .notRequested)

        // Test setting different contexts
        viewModel.locationPermissionContext = .shareWithHomeAssistant
        #expect(viewModel.locationPermissionContext == .shareWithHomeAssistant)

        viewModel.locationPermissionContext = .secureLocalConnection
        #expect(viewModel.locationPermissionContext == .secureLocalConnection)

        viewModel.locationPermissionContext = .lessSecureLocalConnection
        #expect(viewModel.locationPermissionContext == .lessSecureLocalConnection)

        viewModel.locationPermissionContext = .notRequested
        #expect(viewModel.locationPermissionContext == .notRequested)
    }
}

// MARK: - Location Manager Delegate Tests

@Suite(
    "OnboardingPermissionsNavigationViewModel Location Delegate Tests",
    .isolatedEnvironment { $0.servers = FakeServerManager() }
)
struct OnboardingPermissionsNavigationViewModelLocationDelegateTests {
    @Test("Location manager authorization change - when in use granted")
    func locationManagerAuthorizationChangeWhenInUse() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)
        viewModel.locationPermissionContext = .shareWithHomeAssistant

        // Create a mock location manager
        let mockLocationManager = MockCLLocationManager()
        mockLocationManager.authorizationStatus = .authorizedWhenInUse

        // Simulate authorization change
        viewModel.locationManagerDidChangeAuthorization(mockLocationManager)

        // Should advance to next step
        #expect(viewModel.currentStepIndex == 1)
    }

    @Test("Location manager authorization change - denied")
    func locationManagerAuthorizationChangeDenied() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        let mockLocationManager = MockCLLocationManager()
        mockLocationManager.authorizationStatus = .denied

        viewModel.locationManagerDidChangeAuthorization(mockLocationManager)

        // Should disable location sensor
        let locationPrivacy = server.info.setting(for: .locationPrivacy)
        #expect(locationPrivacy == .never)
    }

    @Test("Location manager authorization change - denied after less secure selection advances")
    func locationManagerAuthorizationChangeDeniedAfterLessSecureSelectionAdvances() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)
        viewModel.navigateToStep(.localAccess)
        viewModel.locationPermissionContext = .lessSecureLocalConnection

        let mockLocationManager = MockCLLocationManager()
        mockLocationManager.authorizationStatus = .denied

        viewModel.locationManagerDidChangeAuthorization(mockLocationManager)

        #expect(server.info.setting(for: .locationPrivacy) == .never)
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
        #expect(viewModel.currentStep == .completion)
    }

    @Test("Location manager authorization change - when in use after less secure selection advances")
    func locationManagerAuthorizationChangeWhenInUseAfterLessSecureSelectionAdvances() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)
        viewModel.navigateToStep(.localAccess)
        viewModel.locationPermissionContext = .lessSecureLocalConnection

        let mockLocationManager = MockCLLocationManager()
        mockLocationManager.authorizationStatus = .authorizedWhenInUse

        viewModel.locationManagerDidChangeAuthorization(mockLocationManager)

        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
        #expect(viewModel.currentStep == .completion)
    }

    @Test("Location manager authorization change - not determined")
    func locationManagerAuthorizationChangeNotDetermined() async throws {
        let server = OnboardingTestServers.standard
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)
        let initialStepIndex = viewModel.currentStepIndex

        let mockLocationManager = MockCLLocationManager()
        mockLocationManager.authorizationStatus = .notDetermined

        viewModel.locationManagerDidChangeAuthorization(mockLocationManager)

        // Should not advance step
        #expect(viewModel.currentStepIndex == initialStepIndex)
    }
}

// MARK: - Privacy Step Tests

@Suite("OnboardingPermissionsNavigationViewModel Privacy Step Tests", .sharedState)
struct OnboardingPermissionsNavigationViewModelPrivacyTests {
    @Test("A server added next to an existing one asks for the privacy choices")
    func additionalServerReplacesLocationStepWithPrivacyStep() async throws {
        let server = OnboardingTestServers.standard
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = Self.serverManager(containing: server, alongsideOtherServers: 1)

        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == [.disclaimer, .privacy, .localAccess, .homeNetwork, .completion])
        #expect(viewModel.steps.contains(.location) == false)
    }

    @Test("The app's first server keeps the location permission step")
    func firstServerKeepsLocationStep() async throws {
        let server = OnboardingTestServers.standard
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = Self.serverManager(containing: server, alongsideOtherServers: 0)

        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server)

        #expect(viewModel.steps == OnboardingPermissionsNavigationViewModel.StepID.default)
        #expect(viewModel.steps.contains(.privacy) == false)
    }

    @Test("Custom steps are used as given for an additional server")
    func customStepsAreNotRewrittenForAdditionalServer() async throws {
        let server = OnboardingTestServers.standard
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = Self.serverManager(containing: server, alongsideOtherServers: 1)

        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: OnboardingPermissionsNavigationViewModel.StepID.updateLocationPermission
        )

        #expect(viewModel.steps == OnboardingPermissionsNavigationViewModel.StepID.updateLocationPermission)
    }

    @Test("Choosing to send nothing stores both settings and moves on without asking for a permission")
    func savingPrivacyChoicesWithoutLocationStoresSettings() async throws {
        let server = OnboardingTestServers.standard
        let previousStatus = Current.location.permissionStatus
        defer { Current.location.permissionStatus = previousStatus }
        Current.location.permissionStatus = { .notDetermined }

        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: [.privacy, .completion]
        )

        viewModel.savePrivacyChoices(locationPrivacy: .never, sensorPrivacy: .none)

        #expect(server.info.setting(for: .locationPrivacy) == .never)
        #expect(server.info.setting(for: .sensorPrivacy) == ServerSensorPrivacy.none)
        #expect(viewModel.currentStep == .completion)
        #expect(viewModel.locationPermissionContext == .notRequested)
    }

    @Test("A location choice is kept and applied once the permission is already granted")
    func savingPrivacyChoicesAppliesChosenLevelWhenPermissionIsGranted() async throws {
        let server = OnboardingTestServers.standard
        let previousStatus = Current.location.permissionStatus
        defer { Current.location.permissionStatus = previousStatus }
        Current.location.permissionStatus = { .authorizedAlways }

        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: [.privacy, .completion]
        )

        viewModel.savePrivacyChoices(locationPrivacy: .zoneOnly, sensorPrivacy: .all)

        #expect(server.info.setting(for: .locationPrivacy) == .zoneOnly)
        #expect(server.info.setting(for: .sensorPrivacy) == .all)
        #expect(viewModel.locationPermissionContext == .shareWithHomeAssistant)
        #expect(viewModel.currentStep == .completion)
    }

    @Test("A location choice made while the permission is denied is stored and does not strand the flow")
    func savingPrivacyChoicesMovesOnWhenPermissionIsDenied() async throws {
        let server = OnboardingTestServers.standard
        let previousStatus = Current.location.permissionStatus
        defer { Current.location.permissionStatus = previousStatus }
        Current.location.permissionStatus = { .denied }

        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: [.privacy, .completion]
        )

        viewModel.savePrivacyChoices(locationPrivacy: .exact, sensorPrivacy: .all)

        #expect(server.info.setting(for: .locationPrivacy) == .exact)
        #expect(server.info.setting(for: .sensorPrivacy) == .all)
        #expect(viewModel.currentStep == .completion)
        // The Settings app is not opened and no permission is requested for a stored choice.
        #expect(viewModel.locationPermissionContext == .notRequested)
    }

    @Test("Denying the location permission on the privacy step stores never and moves on")
    func denyingTheLocationPermissionOnThePrivacyStepAdvances() async throws {
        let server = OnboardingTestServers.standard
        let previousStatus = Current.location.permissionStatus
        defer { Current.location.permissionStatus = previousStatus }
        Current.location.permissionStatus = { .notDetermined }

        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: [.privacy, .completion]
        )

        viewModel.savePrivacyChoices(locationPrivacy: .exact, sensorPrivacy: .all)
        #expect(viewModel.currentStep == .privacy)

        let locationManager = MockCLLocationManager()
        locationManager.authorizationStatus = .denied
        viewModel.locationManagerDidChangeAuthorization(locationManager)

        #expect(server.info.setting(for: .locationPrivacy) == .never)
        #expect(viewModel.currentStep == .completion)
    }

    /// A registry holding the server being onboarded, plus `alongsideOtherServers` already onboarded ones.
    private static func serverManager(
        containing server: Server,
        alongsideOtherServers count: Int
    ) -> FakeServerManager {
        let manager = FakeServerManager()
        for _ in 0 ..< count {
            manager.addFake()
        }
        manager.add(identifier: server.identifier, serverInfo: server.info)
        return manager
    }
}

// MARK: - Servers

/// Fresh servers shaped like `ServerFixture.standard` and `.withRemoteConnection`. The fixtures keep their
/// info in shared statics that other suites reset and change while these tests run, and these tests
/// change the server they onboard.
private enum OnboardingTestServers {
    static var standard: Server {
        make(identifier: "123", name: "A Name", connection: .init(
            externalURL: nil,
            internalURL: nil,
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "",
            webhookSecret: nil,
            internalSSIDs: nil,
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(exceptions: []),
            connectionAccessSecurityLevel: .undefined
        ), version: "123")
    }

    static var withRemoteConnection: Server {
        make(identifier: "remote", name: "Remote Server", connection: .init(
            externalURL: URL(string: "https://external.example.com"),
            internalURL: URL(string: "http://internal.example.com"),
            cloudhookURL: URL(string: "https://hooks.nabu.casa/webhook-id"),
            remoteUIURL: URL(string: "https://ui.nabu.casa"),
            webhookID: "webhook-id",
            webhookSecret: "webhook-secret",
            internalSSIDs: nil,
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(exceptions: []),
            connectionAccessSecurityLevel: .undefined
        ), version: "2023.12.0")
    }

    private static func make(
        identifier: String,
        name: String,
        connection: ConnectionInfo,
        version: Version
    ) -> Server {
        var info = ServerInfo(
            name: name,
            connection: connection,
            token: .init(accessToken: "", refreshToken: "", expiration: Date()),
            version: version
        )
        return Server(identifier: .init(rawValue: identifier), getter: {
            info
        }, setter: { newInfo in
            info = newInfo
            return true
        })
    }
}

// MARK: - Mock Classes

/// Mock CLLocationManager for testing
class MockCLLocationManager: CLLocationManager {
    private var _authorizationStatus: CLAuthorizationStatus = .notDetermined

    override var authorizationStatus: CLAuthorizationStatus {
        get { _authorizationStatus }
        set { _authorizationStatus = newValue }
    }
}
