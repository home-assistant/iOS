@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The home network step of onboarding: it starts from the Wi-Fi network the device is on, and only
/// moves on once a network name is given.
///
/// `.sharedState`: the screen reads the current network from the process-wide `Current.connectivity`.
@Suite(.sharedState)
@MainActor
struct HomeNetworkInputViewTests {
    private final class Submissions {
        var contexts: [HomeNetworkInputView.SubmitContext] = []
    }

    private func withScreen(
        network: NetworkState,
        _ body: (SwiftUIScreenDriver, Submissions) async throws -> Void
    ) async throws {
        let previous = Current.connectivity.currentNetworkState
        Current.connectivity.currentNetworkState = { network }
        defer { Current.connectivity.currentNetworkState = previous }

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

    private func textFieldText(_ driver: SwiftUIScreenDriver) -> String? {
        driver.views(of: UITextField.self).first?.text
    }

    @Test func submitsTheCurrentNetwork() async throws {
        try await withScreen(network: NetworkState(
            ssid: "Home Wi-Fi",
            hardwareAddress: "aa:bb"
        )) { driver, submissions in
            await #expect(driver.waitUntil { textFieldText(driver) == "Home Wi-Fi" })

            await #expect(driver.tapButton(titled: L10n.Onboarding.NetworkInput.PrimaryButton.title))

            let context = try #require(submissions.contexts.first)
            #expect(context.networkName == "Home Wi-Fi")
            #expect(context.hardwareAddress == "aa:bb")
        }
    }

    @Test func aTypedNameIsTrimmed() async throws {
        try await withScreen(network: NetworkState()) { driver, submissions in
            await driver.type("  Typed Network ")
            await #expect(driver.tapButton(titled: L10n.Onboarding.NetworkInput.PrimaryButton.title))

            #expect(submissions.contexts.first?.networkName == "Typed Network")
        }
    }

    @Test func returnSubmitsTheTypedName() async throws {
        try await withScreen(network: NetworkState()) { driver, submissions in
            await driver.type("Typed Network")
            await driver.pressReturn()

            #expect(submissions.contexts.first?.networkName == "Typed Network")
        }
    }

    @Test func learnMoreMakesRoomForTheKeyboard() async throws {
        try await withScreen(network: NetworkState()) { driver, _ in
            let learnMore = L10n.SettingsDetails.learnMore
            await #expect(driver.accessibilityLabels().contains(learnMore))

            await driver.beginEditing()
            await #expect(!driver.accessibilityLabels().contains(learnMore))

            await driver.endEditing()
            await #expect(driver.accessibilityLabels().contains(learnMore))
        }
    }

    @Test func anEmptyNameAsksForOne() async throws {
        try await withScreen(network: NetworkState()) { driver, submissions in
            await driver.type("   ")
            await #expect(driver.tapButton(titled: L10n.Onboarding.NetworkInput.PrimaryButton.title))

            await #expect(driver.waitUntil { driver.alert != nil })
            #expect(driver.alert?.title == L10n.Onboarding.NetworkInput.NoNetwork.Alert.title)
            await driver.tapAlertButton(L10n.okLabel)
            #expect(submissions.contexts.isEmpty)
        }
    }
}
