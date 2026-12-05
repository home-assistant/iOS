@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The onboarding container answering its prompts and finishing: the certificate trust alert, the
/// client certificate import (as a sheet and as a page), the permissions steps ending the flow, and
/// the container closing once onboarding completes.
///
/// `.sharedState`: the tests swap `Current.bonjour`, `Current.onboardingObservation`,
/// `Current.location`, `Current.servers` and `Current.e2eClientCertificateFile`, and register an app coordinator with
/// the process-wide scene manager.
@Suite(.sharedState)
@MainActor
struct OnboardingNavigationViewInteractionTests {
    private final class StateRecorder: OnboardingStateObserver {
        var states: [OnboardingState] = []

        func onboardingStateDidChange(to state: OnboardingState) {
            states.append(state)
        }
    }

    private final class Answers {
        var trusted = 0
        var distrusted = 0
        var imported: [ClientCertificate] = []
        var cancelled = 0
    }

    private struct Screen {
        let driver: SwiftUIScreenDriver
        let presenter: OnboardingAuthPresenter
        let observation: OnboardingStateObservation
        let recorder: StateRecorder
        let coordinator: MockAppCoordinator
    }

    private func withScreen(
        style: OnboardingStyle = .initial,
        presented: Bool = false,
        _ body: (Screen) async throws -> Void
    ) async throws {
        let previousBonjour = Current.bonjour
        let previousObservation = Current.onboardingObservation
        let previousStatus = Current.location.permissionStatus
        let previousServers = Current.servers
        Current.bonjour = { MockBonjour() }
        Current.servers = FakeServerManager()
        let observation = OnboardingStateObservation()
        Current.onboardingObservation = observation
        Current.location.permissionStatus = { .authorizedWhenInUse }
        defer {
            Current.bonjour = previousBonjour
            Current.onboardingObservation = previousObservation
            Current.location.permissionStatus = previousStatus
            Current.servers = previousServers
        }
        let recorder = StateRecorder()
        observation.register(observer: recorder)
        let coordinator = MockAppCoordinator()
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        Current.sceneManager.registerAppCoordinator(coordinator)
        defer {
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }

        let presenter = OnboardingAuthPresenter()
        let container = OnboardingNavigationView(onboardingStyle: style, presenter: presenter)
        let driver: SwiftUIScreenDriver
        if presented {
            driver = await SwiftUIScreenDriver.show(Color.clear, size: CGSize(width: 390, height: 844))
            driver.host.present(UIHostingController(rootView: container), animated: false)
            await driver.settle()
        } else {
            driver = await SwiftUIScreenDriver.show(
                container,
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
        }
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        try await body(Screen(
            driver: driver,
            presenter: presenter,
            observation: observation,
            recorder: recorder,
            coordinator: coordinator
        ))
    }

    private func clientCertificateRequest(_ answers: Answers) -> OnboardingClientCertificateRequest {
        OnboardingClientCertificateRequest(
            onImport: { answers.imported.append($0) },
            onCancel: { answers.cancelled += 1 }
        )
    }

    // MARK: - Certificate trust

    @Test(arguments: [true, false])
    func theCertificateTrustAlertPassesOnTheAnswer(trust: Bool) async throws {
        try await withScreen { screen in
            let answers = Answers()
            screen.presenter.certificateTrustRequest = OnboardingCertificateTrustRequest(
                message: "The certificate is self-signed",
                onTrust: { answers.trusted += 1 },
                onDontTrust: { answers.distrusted += 1 }
            )

            await #expect(screen.driver.waitUntil { screen.driver.alert != nil })
            await screen.driver.tapAlertButton(
                trust
                    ? L10n.Onboarding.ConnectionTestResult.CertificateError.actionTrust
                    : L10n.Onboarding.ConnectionTestResult.CertificateError.actionDontTrust
            )

            #expect(answers.trusted == (trust ? 1 : 0))
            #expect(answers.distrusted == (trust ? 0 : 1))
            await #expect(screen.driver.waitUntil { screen.presenter.certificateTrustRequest == nil })
        }
    }

    // MARK: - Client certificate

    @Test func cancellingTheClientCertificateSheetCancelsTheRequest() async throws {
        try await withScreen { screen in
            let answers = Answers()
            screen.presenter.present(clientCertificateRequest: clientCertificateRequest(answers))
            await #expect(screen.driver.waitUntil { screen.driver.presented != nil })

            await #expect(screen.driver.tapButton(titled: L10n.cancelLabel))

            #expect(answers.cancelled == 1)
            #expect(answers.imported.isEmpty)
        }
    }

    @Test func theClientCertificateSheetHandsOverTheImport() async throws {
        let file = try ClientCertificateFixture.writeToTemporaryFile()
        let previousFile = Current.e2eClientCertificateFile
        Current.e2eClientCertificateFile = file
        defer {
            Current.e2eClientCertificateFile = previousFile
            try? FileManager.default.removeItem(at: file)
        }

        try await withScreen { screen in
            let answers = Answers()
            screen.presenter.present(clientCertificateRequest: clientCertificateRequest(answers))
            await #expect(screen.driver.waitUntil { screen.driver.presented != nil })

            try await importFixture(screen.driver)

            await #expect(screen.driver.waitUntil { !answers.imported.isEmpty })
            let certificate = try #require(answers.imported.first)
            try? ClientCertificateManager.shared.delete(certificate: certificate)
            #expect(certificate.displayName == ClientCertificateFixture.displayName)
        }
    }

    @Test func theClientCertificatePageCanImportOrCancel() async throws {
        let file = try ClientCertificateFixture.writeToTemporaryFile()
        let previousFile = Current.e2eClientCertificateFile
        Current.e2eClientCertificateFile = file
        defer {
            Current.e2eClientCertificateFile = previousFile
            try? FileManager.default.removeItem(at: file)
        }

        try await withScreen { screen in
            let cancelled = Answers()
            screen.presenter.push(.clientCertificate(clientCertificateRequest(cancelled)))
            await #expect(screen.driver.waitUntil { screen.driver.depth == 2 })
            await #expect(screen.driver.tapButton(titled: L10n.cancelLabel))
            #expect(cancelled.cancelled == 1)

            screen.presenter.popToRoot()
            await #expect(screen.driver.waitUntil { screen.driver.depth == 1 })

            let imported = Answers()
            screen.presenter.push(.clientCertificate(clientCertificateRequest(imported)))
            await #expect(screen.driver.waitUntil { screen.driver.depth == 2 })
            try await importFixture(screen.driver)

            await #expect(screen.driver.waitUntil { !imported.imported.isEmpty })
            let certificate = try #require(imported.imported.first)
            try? ClientCertificateManager.shared.delete(certificate: certificate)
        }
    }

    private func importFixture(_ driver: SwiftUIScreenDriver) async throws {
        await #expect(driver.tapButton(titled: L10n.Onboarding.ClientCertificate.selectFileButton))
        await #expect(driver.waitUntil { driver.alert != nil })
        let field = try #require(driver.alert?.textFields?.first)
        field.text = ClientCertificateFixture.password
        field.sendActions(for: .editingChanged)
        NotificationCenter.default.post(name: UITextField.textDidChangeNotification, object: field)
        await driver.settle()
        guard let alert = driver.alert,
              let action = alert.actions.first(where: {
                  $0.title == L10n.Onboarding.ClientCertificate.PasswordPrompt.importButton
              }),
              let block = action.value(forKey: "handler") else {
            Issue.record("no import button in the password prompt")
            return
        }
        typealias Handler = @convention(block) (UIAlertAction) -> Void
        unsafeBitCast(block as AnyObject, to: Handler.self)(action)
        alert.presentingViewController?.dismiss(animated: false)
        await driver.settle()
    }

    // MARK: - Finishing

    @Test func thePermissionsStepsCompleteOnboarding() async throws {
        try await withScreen { screen in
            // An HTTPS address leaves only the location permission to ask for.
            let server = Server.fake { info in
                info.connection.set(address: URL(string: "https://127.0.0.1:9"), for: .external)
            }
            screen.presenter.push(.permissions(server))
            await #expect(screen.driver.waitUntil { screen.driver.depth == 2 })

            await #expect(screen.driver.tapButton(titled: L10n.Onboarding.LocationAccess.PrimaryAction.title))

            await #expect(screen.driver.waitUntil { screen.recorder.states == [.complete] })
            #expect(screen.presenter.path.isEmpty)
            await #expect(screen.driver.waitUntil { screen.coordinator.setupCallCount == 1 })
        }
    }

    @Test func addingAServerClosesOnceOnboardingCompletes() async throws {
        try await withScreen(style: .secondary, presented: true) { screen in
            #expect(screen.driver.presented != nil)
            screen.observation.complete()
            await #expect(screen.driver.waitUntil { screen.driver.presented == nil })
            #expect(screen.coordinator.setupCallCount == 0)
        }
    }
}
