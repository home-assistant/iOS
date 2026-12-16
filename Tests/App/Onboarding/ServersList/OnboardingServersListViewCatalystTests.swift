@testable import HomeAssistant
import ObjectMapper
import PromiseKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The server discovery list on Mac Catalyst, where sheets don't take mouse input reliably: manual
/// entry, the automatic connection prompt and connection errors are pages pushed onto the stack, and
/// the help button opens the getting started guide in the browser.
///
/// `.sharedState`: the tests switch the process-wide `Current.isCatalyst` and replace
/// `Current.bonjour` and `URLOpener.shared`.
@Suite(.sharedState)
@MainActor
struct OnboardingServersListViewCatalystTests {
    private struct Screen {
        let driver: SwiftUIScreenDriver
        let viewModel: OnboardingServersListViewModel
        let presenter: OnboardingAuthPresenter
        let auth: SettledOnboardingAuth
        let opener: MockURLOpener
    }

    private static let loopback = URL(string: "http://127.0.0.1:9")!

    private func withCatalyst(_ body: () async throws -> Void) async rethrows {
        let previousCatalyst = Current.isCatalyst
        let previousBonjour = Current.bonjour
        let previousInvite = Current.appSessionValues.inviteURL
        let previousOpener = URLOpener.shared
        Current.isCatalyst = true
        Current.appSessionValues.inviteURL = nil
        defer {
            Current.isCatalyst = previousCatalyst
            Current.bonjour = previousBonjour
            Current.appSessionValues.inviteURL = previousInvite
            URLOpener.shared = previousOpener
        }
        try await body()
    }

    private func withScreen(_ body: (Screen) async throws -> Void) async throws {
        try await withCatalyst {
            let bonjour = MockBonjour()
            Current.bonjour = { bonjour }
            let opener = MockURLOpener()
            URLOpener.shared = opener

            let presenter = OnboardingAuthPresenter()
            let driver = await SwiftUIScreenDriver.show(
                OnboardingServersListView(onboardingStyle: .initial, presenter: presenter),
                size: CGSize(width: 390, height: 844)
            )
            defer { driver.close() }

            let viewModel = try #require(bonjour.observer as? OnboardingServersListViewModel)
            let auth = SettledOnboardingAuth(outcome: Promise<Server>.pending().promise)
            viewModel.makeAuthentication = { auth }
            viewModel.discoveryAdoptionTimeout = 0
            try await body(Screen(
                driver: driver,
                viewModel: viewModel,
                presenter: presenter,
                auth: auth,
                opener: opener
            ))
        }
    }

    @Test func helpOpensTheGettingStartedGuide() async throws {
        try await withScreen { screen in
            #expect(screen.driver.barButtons.count == 1)
            await screen.driver.tapBarButton(0)

            #expect(screen.opener.openedURLs.map(\.url) == [AppConstants.WebURLs.homeAssistantGetStarted])
        }
    }

    @Test func manualEntryIsAPage() async throws {
        try await withScreen { screen in
            let driver = screen.driver
            await #expect(driver.tapButton(titled: L10n.Onboarding.Scanning.Manual.Button.title))
            await #expect(driver.waitUntil { driver.depth == 2 })
            #expect(driver.presented == nil)

            await driver.type(Self.loopback.absoluteString)
            await #expect(driver.tapButton(titled: L10n.Onboarding.ManualUrlEntry.PrimaryAction.title))

            await #expect(driver.waitUntil { driver.depth == 1 })
            await #expect(driver.waitUntil { !screen.auth.authenticatedInstances.isEmpty })
            #expect(screen.auth.authenticatedInstances.first?.internalOrExternalURL == Self.loopback)
        }
    }

    @Test func theAutomaticConnectionPromptIsAPage() async throws {
        try await withScreen { screen in
            let driver = screen.driver
            screen.viewModel.discoveredInstances = try [DiscoveredHomeAssistant(
                JSON: ["uuid": "lab", "internal_url": Self.loopback.absoluteString, "location_name": "Lab"],
                context: nil
            )]
            await #expect(driver.waitUntil(timeout: 30) { driver.depth == 2 })
            #expect(driver.presented == nil)

            await #expect(driver.tapButton(titled: L10n.Onboarding.Servers.AutoConnect.button))

            await #expect(driver.waitUntil { driver.depth == 1 })
            await #expect(driver.waitUntil { screen.auth.authenticatedInstances.map(\.uuid) == ["lab"] })
        }
    }

    @Test func aConnectionErrorIsAPage() async throws {
        try await withCatalyst {
            let previousBonjour = Current.bonjour
            Current.bonjour = { MockBonjour() }
            defer { Current.bonjour = previousBonjour }
            let viewModel = OnboardingServersListViewModel(shouldDismissOnSuccess: false)
            viewModel.makeAuthentication = { SettledOnboardingAuth(outcome: Promise(error: URLError(.timedOut))) }
            let presenter = OnboardingAuthPresenter()

            try viewModel.selectInstance(DiscoveredHomeAssistant(
                JSON: ["uuid": "lab", "internal_url": Self.loopback.absoluteString, "location_name": "Lab"],
                context: nil
            ), presenter: presenter)

            let deadline = Date().addingTimeInterval(30)
            while presenter.path.isEmpty, Date() < deadline {
                try await Task.sleep(nanoseconds: 10_000_000)
            }
            guard case .connectionError = presenter.path.last else {
                Issue.record("expected the connection error page, got \(presenter.path)")
                return
            }
            #expect(!viewModel.showError)
            #expect(viewModel.currentlyInstanceLoading == nil)
        }
    }
}
