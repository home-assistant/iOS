import Foundation
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The What's New sheet closes from its button, and opens linked items in a Safari sheet.
@MainActor
struct WhatsNewViewTests {
    private let release = WhatsNewRelease(
        id: WhatsNewReleaseId("whats-new-view-test"),
        version: .init(major: 2026, minor: 6, patch: 0),
        targetPlatforms: [.iPhone],
        items: [
            WhatsNewItem(
                id: "link",
                title: "Read the release notes",
                body: "Everything that changed.",
                icon: .sfSymbol(.checkmark),
                destination: .link(URL(string: "http://127.0.0.1:9/release-notes")!)
            ),
        ]
    )

    /// Presents the sheet over a host of its own and waits until it is on screen.
    private func present() async -> (SwiftUIScreenDriver, UIViewController) {
        let driver = await SwiftUIScreenDriver.show(
            Color.clear,
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        let sheet = UIHostingController(rootView: WhatsNewView(release: release, onViewed: {}))
        driver.host.present(sheet, animated: false)
        _ = await driver.waitUntil { sheet.presentingViewController != nil }
        return (driver, sheet)
    }

    @Test func continueClosesTheSheet() async {
        let (driver, sheet) = await present()
        defer { driver.close() }

        await #expect(driver.tapButton(titled: L10n.continueLabel))
        await #expect(driver.waitUntil { sheet.presentingViewController == nil })
    }

    @Test func aLinkedItemOpensInASafariSheet() async {
        let (driver, sheet) = await present()
        defer {
            sheet.dismiss(animated: false)
            driver.close()
        }

        let labels = await driver.accessibilityLabels()
        let row = labels.first { $0.contains("Read the release notes") }
        #expect(row != nil)
        if let row {
            await #expect(driver.tapButton(titled: row))
        }
        await #expect(driver.waitUntil { sheet.presentedViewController != nil })
    }
}
