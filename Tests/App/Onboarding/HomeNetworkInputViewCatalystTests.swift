@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The home network step on Mac Catalyst, where the network can also be recognized by the hardware
/// address of the router: that field appears once an address is known, and either value is enough
/// to move on.
///
/// `.sharedState`: the tests switch the process-wide `Current.isCatalyst` and
/// `Current.connectivity`, which the screen reads as it renders and appears.
@Suite(.sharedState)
@MainActor
struct HomeNetworkInputViewCatalystTests {
    private final class Submissions {
        var contexts: [HomeNetworkInputView.SubmitContext] = []
    }

    private func withScreen(
        network: NetworkState = NetworkState(hardwareAddress: "aa:bb:cc:dd:ee:ff"),
        _ body: (SwiftUIScreenDriver, Submissions) async throws -> Void
    ) async throws {
        let previousCatalyst = Current.isCatalyst
        let previousNetwork = Current.connectivity.currentNetworkState
        Current.isCatalyst = true
        Current.connectivity.currentNetworkState = { network }
        defer {
            Current.isCatalyst = previousCatalyst
            Current.connectivity.currentNetworkState = previousNetwork
        }

        let submissions = Submissions()
        let driver = await SwiftUIScreenDriver.show(
            HomeNetworkInputView(onNext: { submissions.contexts.append($0) }),
            size: CGSize(width: 390, height: 844)
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        try await body(driver, submissions)
    }

    @Test func theHardwareAddressAloneIsEnough() async throws {
        try await withScreen { driver, submissions in
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(L10n.Onboarding.NetworkInput.Hardware.InputField.title))

            await #expect(driver.tapButton(titled: L10n.Onboarding.NetworkInput.PrimaryButton.title))

            let context = try #require(submissions.contexts.first)
            #expect(context.networkName == "")
            #expect(context.hardwareAddress == "aa:bb:cc:dd:ee:ff")
        }
    }

    @Test func neitherValueAsksForOne() async throws {
        try await withScreen(network: NetworkState()) { driver, submissions in
            let labels = await driver.accessibilityLabels()
            #expect(!labels.contains(L10n.Onboarding.NetworkInput.Hardware.InputField.title))
            await #expect(driver.tapButton(titled: L10n.Onboarding.NetworkInput.PrimaryButton.title))

            await #expect(driver.waitUntil { driver.alert != nil })
            #expect(submissions.contexts.isEmpty)
        }
    }
}
