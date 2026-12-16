@testable import HomeAssistant
import ObjectMapper
import PromiseKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Driving the server discovery list the way a person would: picking a discovered server, typing an
/// address, answering an invitation, and leaving the screen. The authentication each choice starts
/// never settles, so nothing is contacted; the tests look at what was handed to it.
///
/// `.sharedState`: the tests replace the process-wide `Current.bonjour` and the pending invitation.
@Suite(.sharedState)
@MainActor
struct OnboardingServersListViewInteractionTests {
    private struct Screen {
        let driver: SwiftUIScreenDriver
        let viewModel: OnboardingServersListViewModel
        let bonjour: MockBonjour
        let presenter: OnboardingAuthPresenter
        let auth: SettledOnboardingAuth
    }

    private static let loopback = URL(string: "http://127.0.0.1:9")!

    /// Shows the list, either as the window's screen or presented in a sheet over it (to see it
    /// dismiss itself).
    private func withScreen(
        style: OnboardingStyle = .initial,
        prefillURL: URL? = nil,
        presented: Bool = false,
        _ body: (Screen) async throws -> Void
    ) async throws {
        let bonjour = MockBonjour()
        let previousBonjour = Current.bonjour
        let previousInvite = Current.appSessionValues.inviteURL
        Current.bonjour = { bonjour }
        Current.appSessionValues.inviteURL = nil
        defer {
            Current.bonjour = previousBonjour
            Current.appSessionValues.inviteURL = previousInvite
        }

        let presenter = OnboardingAuthPresenter()
        let list = OnboardingServersListView(prefillURL: prefillURL, onboardingStyle: style, presenter: presenter)
        let driver: SwiftUIScreenDriver
        if presented {
            driver = await SwiftUIScreenDriver.show(Color.clear, size: CGSize(width: 390, height: 844))
            driver.host.present(UIHostingController(rootView: NavigationStack { list }), animated: false)
            await driver.settle()
        } else {
            driver = await SwiftUIScreenDriver.show(list, size: CGSize(width: 390, height: 844))
        }
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        let viewModel = try #require(bonjour.observer as? OnboardingServersListViewModel)
        let auth = SettledOnboardingAuth(outcome: Promise<Server>.pending().promise)
        viewModel.makeAuthentication = { auth }
        viewModel.discoveryAdoptionTimeout = 0
        try await body(Screen(driver: driver, viewModel: viewModel, bonjour: bonjour, presenter: presenter, auth: auth))
    }

    private func discovered(_ name: String) throws -> DiscoveredHomeAssistant {
        try DiscoveredHomeAssistant(
            JSON: ["uuid": "id-\(name)", "internal_url": Self.loopback.absoluteString, "location_name": name],
            context: nil
        )
    }

    @Test func tappingADiscoveredServerConnectsToIt() async throws {
        try await withScreen { screen in
            screen.viewModel.discoveredInstances = try [discovered("Lab"), discovered("Cabin")]
            screen.viewModel.showCenterLoader = false
            await screen.driver.settle()

            let labels = await screen.driver.accessibilityLabels()
            let cabin = try #require(labels.first { $0.contains("Cabin") })
            await #expect(screen.driver.tapButton(titled: cabin))

            await #expect(screen.driver.waitUntil { !screen.auth.authenticatedInstances.isEmpty })
            #expect(screen.auth.authenticatedInstances.map(\.uuid) == ["id-Cabin"])
            #expect(screen.viewModel.currentlyInstanceLoading?.uuid == "id-Cabin")
        }
    }

    @Test func aTypedAddressIsConnectedToOnceTheSheetCloses() async throws {
        try await withScreen { screen in
            let driver = screen.driver
            await #expect(driver.tapButton(titled: L10n.Onboarding.Scanning.Manual.Button.title))
            await #expect(driver.waitUntil { driver.presented != nil })
            #expect(screen.presenter.holdClientCertificateSheet)

            await driver.type(Self.loopback.absoluteString)
            await #expect(driver.tapButton(titled: L10n.Onboarding.ManualUrlEntry.PrimaryAction.title))

            await #expect(driver.waitUntil { driver.presented == nil })
            await #expect(driver.waitUntil { !screen.auth.authenticatedInstances.isEmpty })
            #expect(screen.auth.authenticatedInstances.first?.internalOrExternalURL == Self.loopback)
            #expect(screen.viewModel.manualInputLoading)
            #expect(!screen.presenter.holdClientCertificateSheet)
        }
    }

    @Test func aClientCertificatePromptClosesManualEntry() async throws {
        try await withScreen { screen in
            let driver = screen.driver
            await #expect(driver.tapButton(titled: L10n.Onboarding.Scanning.Manual.Button.title))
            await #expect(driver.waitUntil { driver.presented != nil })

            screen.presenter.present(clientCertificateRequest: OnboardingClientCertificateRequest(
                onImport: { _ in },
                onCancel: {}
            ))

            await #expect(driver.waitUntil { driver.presented == nil })
            await #expect(driver.waitUntil { !screen.presenter.holdClientCertificateSheet })
            #expect(screen.auth.authenticatedInstances.isEmpty)
        }
    }

    @Test func acceptingAnInvitationConnectsToItsAddress() async throws {
        try await withScreen(prefillURL: Self.loopback) { screen in
            await #expect(screen.driver.tapButton(titled: L10n.Onboarding.Invitation.acceptButton))

            await #expect(screen.driver.waitUntil { !screen.auth.authenticatedInstances.isEmpty })
            #expect(screen.auth.authenticatedInstances.first?.internalOrExternalURL == Self.loopback)
            #expect(screen.viewModel.invitationLoading)
        }
    }

    @Test func rejectingAnInvitationSearchesForServersInstead() async throws {
        try await withScreen(prefillURL: Self.loopback) { screen in
            screen.bonjour.startCalled = false
            Current.appSessionValues.inviteURL = Self.loopback

            await #expect(screen.driver.tapButton(titled: L10n.Onboarding.Invitation.rejectButton))

            #expect(Current.appSessionValues.inviteURL == nil)
            #expect(screen.bonjour.startCalled)
            #expect(screen.viewModel.showCenterLoader)
            let labels = await screen.driver.accessibilityLabels()
            #expect(labels.contains(L10n.Onboarding.Scanning.Manual.Button.title))
            #expect(screen.auth.authenticatedInstances.isEmpty)
        }
    }

    @Test func closingTheAutoConnectPromptKeepsTheList() async throws {
        try await withScreen { screen in
            let driver = screen.driver
            screen.viewModel.discoveredInstances = try [discovered("Lab")]
            await #expect(driver.waitUntil(timeout: 30) { driver.presented != nil })

            // The sheet's only bar button is its close button.
            #expect(driver.barButtons.count == 1)
            await driver.tapBarButton(0)

            await #expect(driver.waitUntil { driver.presented == nil })
            #expect(screen.auth.authenticatedInstances.isEmpty)
            #expect(!screen.viewModel.showCenterLoader)
        }
    }

    // MARK: - Leaving the screen

    @Test func rejectingAnInvitationWhileAddingAServerClosesTheSheet() async throws {
        try await withScreen(style: .secondary, prefillURL: Self.loopback, presented: true) { screen in
            await #expect(screen.driver.tapButton(titled: L10n.Onboarding.Invitation.rejectButton))
            await #expect(screen.driver.waitUntil { screen.driver.presented == nil })
        }
    }

    @Test func cancelClosesTheAddServerSheet() async throws {
        try await withScreen(style: .secondary, presented: true) { screen in
            await #expect(screen.driver.tapBarButton(titled: L10n.cancelLabel))
            await #expect(screen.driver.waitUntil { screen.driver.presented == nil })
        }
    }

    @Test func theInvitationCloseButtonClosesTheSheet() async throws {
        try await withScreen(prefillURL: Self.loopback, presented: true) { screen in
            let buttons = screen.driver.barButtons
            #expect(buttons.count == 1)
            await screen.driver.tapBarButton(0)
            await #expect(screen.driver.waitUntil { screen.driver.presented == nil })
        }
    }

    @Test func finishingOnboardingClosesTheSheet() async throws {
        try await withScreen(presented: true) { screen in
            screen.viewModel.shouldDismiss = true
            await #expect(screen.driver.waitUntil { screen.driver.presented == nil })
        }
    }
}
