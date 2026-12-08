@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Renders the compact server picker with and without the prompt explaining why it was opened, and
/// lists every server.
///
/// `.sharedState`: the picker lists `Current.servers`, which the tests swap.
@Suite(.sharedState)
@MainActor
struct ServerSelectionListViewTests {
    private final class Selection {
        var servers: [Server] = []
        var expanded = 0
    }

    private func show(
        prompt: ServerSelectPrompt?,
        selection: Selection
    ) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            ServerSelectionListView(
                prompt: prompt,
                selectAction: { selection.servers.append($0) },
                expandAction: { selection.expanded += 1 }
            ),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
    }

    @Test(arguments: [nil, "/lovelace/0"])
    func listsEveryServerUnderThePrompt(_ link: String?) async {
        let previousServers = Current.servers
        let servers = FakeServerManager(initial: 2)
        Current.servers = servers
        defer { Current.servers = previousServers }

        let selection = Selection()
        let driver = await show(
            prompt: ServerSelectPrompt(message: L10n.Alerts.OpenUrlFromDeepLink.selectServer, link: link),
            selection: selection
        )
        defer { driver.close() }

        // The prompt row, then one row per server.
        await #expect(driver.waitUntil { driver.rows.count == 3 })
        #expect(driver.rowCount(inSection: 1) == servers.all.count)
        #expect(selection.servers.isEmpty)
    }

    @Test func listsServersWithoutAPrompt() async {
        let previousServers = Current.servers
        Current.servers = FakeServerManager(initial: 1)
        defer { Current.servers = previousServers }

        let driver = await show(prompt: nil, selection: Selection())
        defer { driver.close() }
        await #expect(driver.waitUntil { driver.rows.count == 1 })
    }

    /// Activates the first element whose accessibility label contains `text`, as VoiceOver would.
    private func activateElement(containing text: String, in root: NSObject) -> Bool {
        var stack: [NSObject] = [root]
        while let node = stack.popLast() {
            if node.isAccessibilityElement, node.accessibilityLabel?.contains(text) == true {
                return node.accessibilityActivate()
            }
            if let elements = node.accessibilityElements as? [NSObject] {
                stack.append(contentsOf: elements.reversed())
            } else {
                let count = node.accessibilityElementCount()
                if count > 0, count != NSNotFound {
                    for index in (0 ..< count).reversed() {
                        if let element = node.accessibilityElement(at: index) as? NSObject {
                            stack.append(element)
                        }
                    }
                }
            }
            if let view = node as? UIView {
                stack.append(contentsOf: view.subviews.reversed())
            }
        }
        return false
    }

    @Test func tappingAServerSelectsItAndTheToolbarExpandsOrCloses() async {
        let previousServers = Current.servers
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let server = servers.add(identifier: .init(rawValue: "picker-server"), serverInfo: info)
        Current.servers = servers
        defer { Current.servers = previousServers }

        let selection = Selection()
        let driver = await show(prompt: nil, selection: selection)
        defer { driver.close() }
        await #expect(driver.waitUntil { driver.rows.count == 1 })

        _ = await driver.accessibilityLabels()
        let tapped = await driver.waitUntil {
            driver.window.layoutIfNeeded()
            return activateElement(containing: server.info.name, in: driver.window)
        }
        #expect(tapped)
        #expect(selection.servers.map(\.identifier) == [server.identifier])

        // The settings button expands the sheet; the close button only dismisses it.
        let buttons = driver.barButtons
        #expect(buttons.count == 2)
        for index in buttons.indices {
            await driver.tapBarButton(index)
        }
        #expect(selection.expanded == 1)
        #expect(selection.servers.count == 1)
    }
}
