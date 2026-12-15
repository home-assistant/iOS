import CoreLocation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Walking through the permissions steps by their buttons, with the location permission already
/// granted so no system prompt comes up: each step stores its answer and hands over to the next,
/// and the flow ends by calling back (or dismissing itself when nobody listens).
///
/// `.sharedState`: the tests swap the process-wide `Current.location` and `Current.connectivity`.
@Suite(.sharedState)
@MainActor
struct OnboardingPermissionsNavigationViewFlowTests {
    private final class Finished {
        var count = 0
    }

    private func withFlow(
        steps: [OnboardingPermissionsNavigationViewModel.StepID],
        presented: Bool = false,
        _ body: (SwiftUIScreenDriver, OnboardingPermissionsNavigationViewModel, Server, Finished) async throws -> Void
    ) async throws {
        let previousStatus = Current.location.permissionStatus
        let previousNetwork = Current.connectivity.currentNetworkState
        Current.location.permissionStatus = { .authorizedWhenInUse }
        Current.connectivity.currentNetworkState = { NetworkState(ssid: "Lab Wi-Fi") }
        defer {
            Current.location.permissionStatus = previousStatus
            Current.connectivity.currentNetworkState = previousNetwork
        }

        let server = IdleWebViewController.loopbackServer()
        let viewModel = OnboardingPermissionsNavigationViewModel(onboardingServer: server, steps: steps)
        let finished = Finished()
        let flow = OnboardingPermissionsNavigationView(
            onboardingServer: server,
            viewModel: viewModel,
            onDismiss: presented ? nil : { finished.count += 1 }
        )
        let driver: SwiftUIScreenDriver
        if presented {
            driver = await SwiftUIScreenDriver.show(Color.clear, size: CGSize(width: 390, height: 844))
            driver.host.present(UIHostingController(rootView: NavigationStack { flow }), animated: false)
            await driver.settle()
        } else {
            driver = await SwiftUIScreenDriver.show(flow, size: CGSize(width: 390, height: 844))
        }
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        try await body(driver, viewModel, server, finished)
    }

    private func tap(_ driver: SwiftUIScreenDriver, _ title: String) async {
        await #expect(driver.tapButton(titled: title))
    }

    @Test func theWholeFlowStoresEachAnswer() async throws {
        try await withFlow(steps: [
            .disclaimer,
            .location,
            .localAccess,
            .homeNetwork,
            .completion,
        ]) { driver, viewModel, server, finished in
            await tap(driver, L10n.Onboarding.LocalOnlyDisclaimer.PrimaryButton.title)
            #expect(viewModel.currentStep == .location)

            await driver.settle()
            await tap(driver, L10n.Onboarding.LocationAccess.PrimaryAction.title)
            #expect(viewModel.currentStep == .localAccess)
            #expect(server.info.setting(for: .locationPrivacy) == .exact)

            await driver.settle()
            await tap(driver, L10n.Onboarding.LocalAccess.nextButton)
            #expect(viewModel.currentStep == .homeNetwork)
            #expect(server.info.connection.connectionAccessSecurityLevel == .mostSecure)

            // The step offers the network the device is on, once it has read it; until then the
            // step asks for a name instead, so keep answering until it moves on.
            let deadline = Date().addingTimeInterval(30)
            while viewModel.currentStep != .completion, Date() < deadline {
                await driver.tapButton(titled: L10n.Onboarding.NetworkInput.PrimaryButton.title)
                if driver.alert != nil {
                    await driver.tapAlertButton()
                }
                await driver.settle()
            }
            await #expect(driver.waitUntil { finished.count == 1 })
            #expect(server.info.connection.internalSSIDs == ["Lab Wi-Fi"])
            #expect(viewModel.currentStep == .completion)
        }
    }

    @Test func skippingLocationAndGoingBackFromTheHomeNetwork() async throws {
        try await withFlow(steps: [
            .location,
            .localAccess,
            .homeNetwork,
            .completion,
        ]) { driver, viewModel, server, _ in
            await tap(driver, L10n.Onboarding.LocationAccess.SecondaryAction.title)
            #expect(viewModel.currentStep == .localAccess)
            #expect(server.info.setting(for: .locationPrivacy) == .never)

            await driver.settle()
            await tap(driver, L10n.Onboarding.LocalAccess.nextButton)
            await #expect(driver.waitUntil { driver.barButtons.count == 1 })

            await driver.tapBarButton(0)
            #expect(viewModel.currentStep == .localAccess)
        }
    }

    @Test func choosingTheLessSecureOptionSkipsTheHomeNetwork() async throws {
        try await withFlow(steps: [.localAccess, .homeNetwork, .completion]) { driver, viewModel, server, finished in
            let labels = await driver.accessibilityLabels()
            let lessSecure = try #require(
                labels
                    .first { $0.contains(L10n.Onboarding.LocalAccess.LessSecureOption.title) }
            )
            await tap(driver, lessSecure)
            await tap(driver, L10n.Onboarding.LocalAccess.nextButton)

            #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
            #expect(viewModel.currentStep == .completion)
            await #expect(driver.waitUntil { finished.count == 1 })
        }
    }

    @Test func thePrivacyChoicesAreSaved() async throws {
        try await withFlow(steps: [.privacy, .completion]) { driver, viewModel, server, finished in
            let labels = await driver.accessibilityLabels()
            let zoneOnly = try #require(
                labels
                    .first { $0.contains(ServerLocationPrivacy.zoneOnly.localizedDescription) }
            )
            let noSensors = try #require(labels.first { $0.contains(ServerSensorPrivacy.none.localizedDescription) })
            await tap(driver, zoneOnly)
            await tap(driver, noSensors)
            await tap(driver, L10n.continueLabel)

            #expect(server.info.setting(for: .locationPrivacy) == .zoneOnly)
            #expect(server.info.setting(for: .sensorPrivacy) == ServerSensorPrivacy.none)
            #expect(viewModel.currentStep == .completion)
            await #expect(driver.waitUntil { finished.count == 1 })
        }
    }

    @Test func withoutACallbackTheFlowDismissesItself() async throws {
        try await withFlow(steps: [.completion], presented: true) { driver, _, _, finished in
            await #expect(driver.waitUntil { driver.presented == nil })
            #expect(finished.count == 0)
        }
    }
}
