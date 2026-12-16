@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Using the deep link sheet: expanding the link, adding the server to it when there are several, and
/// copying it.
///
/// `.sharedState`: the server toggle reads `Current.servers`, and copying writes the system pasteboard.
@Suite(.sharedState)
@MainActor
struct DeeplinkViewInteractionTests {
    @Test func theLinkCanBeExpandedNamedAfterTheServerAndCopied() async throws {
        let previousServers = Current.servers
        let previousPasteboard = UIPasteboard.general.string
        defer {
            Current.servers = previousServers
            UIPasteboard.general.string = previousPasteboard
        }
        Current.servers = FakeServerManager.loopback(2)
        let viewModel = DeeplinkViewModel(target: .entity(id: "light.kitchen"), serverName: "Cabin")
        let driver = await SwiftUIScreenDriver.show(
            DeeplinkView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            // Drops the pending reset of the "copied" label along with it.
            viewModel.includeServerChanged()
            driver.close()
        }

        let expanded = await driver.tapButton(titled: L10n.Component.CollapsibleView.expand)
        #expect(expanded)
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.Component.CollapsibleView.collapse))

        await driver.toggleSwitches()
        let included = await driver.waitUntil { viewModel.includeServer }
        #expect(included)
        #expect(viewModel.deeplink.contains("Cabin"))

        let copied = await driver.tapButton(titled: L10n.Deeplink.copyToClipboard)
        #expect(copied)
        #expect(viewModel.didCopy)
        #expect(UIPasteboard.general.string == viewModel.deeplink)
    }
}
