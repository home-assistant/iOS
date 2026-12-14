import CoreLocation
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The permissions flow's less travelled paths: a hardware address as the home network, a refused
/// location permission, flows without a completion step, sensors registered once the privacy
/// choices allow it, and authorization changes that need nothing done.
///
/// `.sharedState`: the tests swap `Current.location`, `Current.servers`, the cached APIs and
/// `URLOpener.shared`, and the view model answers on the main queue.
@Suite(.sharedState)
@MainActor
struct OnboardingPermissionsNavigationViewModelEdgeCaseTests {
    private final class SensorRegisteringAPI: HomeAssistantAPI {
        var registrations = 0

        override func registerSensors(limitedToUniqueIDs uniqueIDs: Set<String>? = nil) -> Promise<Void> {
            registrations += 1
            return .value(())
        }
    }

    private func withLocation(_ status: CLAuthorizationStatus, _ body: () async throws -> Void) async rethrows {
        let previousStatus = Current.location.permissionStatus
        let previousOpener = URLOpener.shared
        Current.location.permissionStatus = { status }
        defer {
            Current.location.permissionStatus = previousStatus
            URLOpener.shared = previousOpener
        }
        try await body()
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }

    @Test func aHardwareAddressIsSavedAsTheHomeNetwork() async {
        let server = IdleWebViewController.loopbackServer()
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: [.homeNetwork, .completion]
        )

        viewModel.saveHomeNetwork(.init(networkName: nil, hardwareAddress: "aa:bb:cc:dd:ee:ff"))

        #expect(server.info.connection.internalHardwareAddresses == ["aa:bb:cc:dd:ee:ff"])
        await #expect(waitUntil { viewModel.storedSSIDSuccessfully })
    }

    @Test func aRefusedPermissionSendsTheUserToSettings() async {
        await withLocation(.denied) {
            let opener = MockURLOpener()
            URLOpener.shared = opener
            let viewModel = OnboardingPermissionsNavigationViewModel(
                onboardingServer: IdleWebViewController.loopbackServer(),
                steps: [.localAccess, .homeNetwork, .completion]
            )

            viewModel.requestLocationPermissionForSecureLocalConnection()

            #expect(opener.openedURLs.map(\.url.absoluteString) == [UIApplication.openSettingsURLString])
            #expect(viewModel.currentStep == .localAccess)
        }
    }

    @Test func aRestrictedPermissionStillSettlesALessSecureChoice() async {
        await withLocation(.restricted) {
            let opener = MockURLOpener()
            URLOpener.shared = opener
            let server = IdleWebViewController.loopbackServer()
            let viewModel = OnboardingPermissionsNavigationViewModel(
                onboardingServer: server,
                steps: [.localAccess, .homeNetwork, .updatePreferencesSuccess]
            )

            viewModel.requestLocationPermissionForLessSecureLocalConnection()

            #expect(opener.openedURLs.isEmpty)
            #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
            #expect(viewModel.currentStep == .updatePreferencesSuccess)
        }
    }

    @Test func aFlowWithoutAnEndStepJustMovesOn() async {
        await withLocation(.authorizedWhenInUse) {
            let viewModel = OnboardingPermissionsNavigationViewModel(
                onboardingServer: IdleWebViewController.loopbackServer(),
                steps: [.localAccess, .homeNetwork]
            )

            viewModel.requestLocationPermissionForLessSecureLocalConnection()

            #expect(viewModel.currentStep == .homeNetwork)
        }
    }

    @Test func sharingAllSensorsRegistersThem() async {
        await withLocation(.denied) {
            let previousServers = Current.servers
            let previousCachedApis = Current.cachedApis
            defer {
                Current.servers = previousServers
                Current.cachedApis = previousCachedApis
            }
            let servers = FakeServerManager()
            let server = IdleWebViewController.loopbackServer()
            servers.all.append(server)
            Current.servers = servers
            let api = SensorRegisteringAPI(server: server)
            Current.setCachedApi(api, for: server.identifier)

            let viewModel = OnboardingPermissionsNavigationViewModel(
                onboardingServer: server,
                steps: [.privacy, .completion]
            )
            viewModel.savePrivacyChoices(locationPrivacy: .exact, sensorPrivacy: .all)

            await #expect(waitUntil { api.registrations == 1 })
            // Location was refused before, so the choice is stored and the flow moves on.
            #expect(viewModel.currentStep == .completion)
        }
    }

    @Test(arguments: [CLAuthorizationStatus.notDetermined, .restricted, .authorizedAlways])
    func authorizationChangesThatNeedNothingDone(status: CLAuthorizationStatus) {
        let server = IdleWebViewController.loopbackServer()
        let viewModel = OnboardingPermissionsNavigationViewModel(
            onboardingServer: server,
            steps: [.location, .completion]
        )
        viewModel.locationPermissionContext = .shareWithHomeAssistant
        let manager = MockCLLocationManager()
        manager.authorizationStatus = status

        viewModel.locationManagerDidChangeAuthorization(manager)

        #expect(viewModel.currentStep == .location)
        #expect(server.info.setting(for: .locationPrivacy) != .never)
    }
}
