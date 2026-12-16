@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Importing a client certificate during onboarding: the file comes from the end-to-end hook (the
/// system file picker cannot be driven from a test), then the password prompt decides whether the
/// import succeeds or why it failed.
///
/// `.sharedState`: the tests set the process-wide `Current.e2eClientCertificateFile` and write the
/// imported identity to the keychain.
@Suite(.sharedState)
@MainActor
struct ClientCertificateOnboardingViewTests {
    private final class Outcome {
        var imported: [ClientCertificate] = []
        var cancelled = 0
    }

    private func withScreen(
        file: URL,
        _ body: (SwiftUIScreenDriver, Outcome) async throws -> Void
    ) async throws {
        let previousFile = Current.e2eClientCertificateFile
        Current.e2eClientCertificateFile = file
        defer { Current.e2eClientCertificateFile = previousFile }

        let outcome = Outcome()
        let driver = await SwiftUIScreenDriver.show(
            ClientCertificateOnboardingView(
                onImport: { outcome.imported.append($0) },
                onCancel: { outcome.cancelled += 1 }
            ),
            size: CGSize(width: 390, height: 844)
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        try await body(driver, outcome)
    }

    /// Picks the file and answers the password prompt with `password`.
    private func importFile(_ driver: SwiftUIScreenDriver, password: String) async throws {
        await #expect(driver.tapButton(titled: L10n.Onboarding.ClientCertificate.selectFileButton))
        await #expect(driver.waitUntil { driver.alert != nil })
        let alert = try #require(driver.alert)
        #expect(alert.title == L10n.Onboarding.ClientCertificate.PasswordPrompt.title)
        let field = try #require(alert.textFields?.first)
        field.text = password
        field.sendActions(for: .editingChanged)
        NotificationCenter.default.post(name: UITextField.textDidChangeNotification, object: field)
        await driver.settle()
        await driver.tapAlertButton(L10n.Onboarding.ClientCertificate.PasswordPrompt.importButton)
    }

    @Test func theRightPasswordImportsTheCertificate() async throws {
        let file = try ClientCertificateFixture.writeToTemporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }

        try await withScreen(file: file) { driver, outcome in
            try await importFile(driver, password: ClientCertificateFixture.password)

            await #expect(driver.waitUntil { !outcome.imported.isEmpty })
            let certificate = try #require(outcome.imported.first)
            defer { try? ClientCertificateManager.shared.delete(certificate: certificate) }
            #expect(certificate.displayName == ClientCertificateFixture.displayName)
            #expect(outcome.cancelled == 0)
        }
    }

    @Test func aWrongPasswordIsExplained() async throws {
        let file = try ClientCertificateFixture.writeToTemporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }

        try await withScreen(file: file) { driver, outcome in
            try await importFile(driver, password: "not the password")

            let message = try #require(ClientCertificateError.invalidPassword.errorDescription)
            await #expect(driver.waitUntil { driver.alert == nil })
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(message))
            #expect(outcome.imported.isEmpty)
        }
    }

    @Test func anUnreadableFileIsExplained() async throws {
        let missing = FileManager.default.temporaryDirectory
            .appendingPathComponent("missing-\(UUID().uuidString).p12")
        let expected: String
        do {
            _ = try Data(contentsOf: missing)
            Issue.record("the file should not exist")
            return
        } catch {
            expected = error.localizedDescription
        }

        try await withScreen(file: missing) { driver, outcome in
            try await importFile(driver, password: "anything")

            await #expect(driver.waitUntil { driver.alert == nil })
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(expected))
            #expect(outcome.imported.isEmpty)
        }
    }

    @Test func thePickerOffersPKCS12Files() {
        #expect(ClientCertificateFile.allowedFormats.contains(.pkcs12))
        #expect(ClientCertificateFile.allowedFormats.count == 3)
    }

    @Test func cancellingThePromptOrTheScreen() async throws {
        let file = try ClientCertificateFixture.writeToTemporaryFile()
        defer { try? FileManager.default.removeItem(at: file) }

        try await withScreen(file: file) { driver, outcome in
            await #expect(driver.tapButton(titled: L10n.Onboarding.ClientCertificate.selectFileButton))
            await #expect(driver.waitUntil { driver.alert != nil })
            await driver.tapAlertButton(L10n.cancelLabel)
            #expect(driver.alert == nil)
            #expect(outcome.imported.isEmpty)

            await #expect(driver.tapButton(titled: L10n.cancelLabel))
            #expect(outcome.cancelled == 1)
        }
    }
}
