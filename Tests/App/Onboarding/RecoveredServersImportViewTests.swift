@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing

/// The screen shown while servers recovered from a backup are imported: it starts the import once,
/// however often it appears.
@MainActor
struct RecoveredServersImportViewTests {
    private final class Imports {
        var count = 0
    }

    @Test func startsTheImportOnceAndSaysWhatIsHappening() async throws {
        let imports = Imports()
        let driver = await SwiftUIScreenDriver.show(
            RecoveredServersImportView(onImport: { imports.count += 1 }),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        #expect(imports.count == 1)
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.Onboarding.ServerImport.title))
        #expect(labels.contains(L10n.Onboarding.ServerImport.message))

        // Appearing again (the window comes back) does not import twice.
        driver.window.isHidden = true
        await driver.settle()
        driver.window.isHidden = false
        await driver.settle()
        #expect(imports.count == 1)
    }
}
