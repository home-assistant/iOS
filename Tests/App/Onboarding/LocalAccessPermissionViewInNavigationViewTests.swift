@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The connection security choice as Settings presents it, in a sheet of its own: it starts on the
/// current choice, saves the one picked, and closes without saving.
@MainActor
struct LocalAccessPermissionViewInNavigationViewTests {
    private final class Choices {
        var levels: [ConnectionSecurityLevel] = []
    }

    private func present(_ choices: Choices) async -> SwiftUIScreenDriver {
        let driver = await SwiftUIScreenDriver.show(Color.clear, size: CGSize(width: 390, height: 844))
        let sheet = LocalAccessPermissionViewInNavigationView(initialSelection: .lessSecure) {
            choices.levels.append($0)
        }
        driver.host.present(UIHostingController(rootView: sheet), animated: false)
        await driver.settle()
        return driver
    }

    @Test func savesTheChoiceThatIsPicked() async throws {
        let choices = Choices()
        let driver = await present(choices)
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        await #expect(driver.tapButton(titled: L10n.saveLabel))
        #expect(choices.levels == [.lessSecure])

        let labels = await driver.accessibilityLabels()
        let secure = try #require(labels.first { $0.contains(L10n.Onboarding.LocalAccess.SecureOption.title) })
        await #expect(driver.tapButton(titled: secure))
        await #expect(driver.tapButton(titled: L10n.saveLabel))
        #expect(choices.levels == [.lessSecure, .mostSecure])
    }

    @Test func closingDoesNotSave() async throws {
        let choices = Choices()
        let driver = await present(choices)
        defer { driver.close() }

        #expect(driver.barButtons.count == 1)
        await driver.tapBarButton(0)

        await #expect(driver.waitUntil { driver.presented == nil })
        #expect(choices.levels.isEmpty)
    }
}
