@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// Typing a server address by hand: the scheme helpers complete a bare host, an address that is
/// not a URL is explained, and the close button leaves without connecting.
@MainActor
struct ManualURLEntryViewInteractionTests {
    private final class Connections {
        var urls: [URL] = []
    }

    /// Presents the entry sheet over an empty screen, as the servers list does.
    private func present(_ connections: Connections, initialURL: String = "") async -> SwiftUIScreenDriver {
        let driver = await SwiftUIScreenDriver.show(Color.clear, size: CGSize(width: 390, height: 844))
        let entry = ManualURLEntryView(initialURL: initialURL) { connections.urls.append($0) }
        driver.host.present(UIHostingController(rootView: entry), animated: false)
        await driver.settle()
        return driver
    }

    private func close(_ driver: SwiftUIScreenDriver) {
        driver.host.dismiss(animated: false)
        driver.close()
    }

    @Test func aSchemeHelperCompletesABareHost() async throws {
        let connections = Connections()
        let driver = await present(connections, initialURL: "camera-lab.invalid:8123")
        defer { close(driver) }

        await #expect(driver.tapButton(titled: "https://camera-lab.invalid:8123"))
        await #expect(driver.tapButton(titled: L10n.Onboarding.ManualUrlEntry.PrimaryAction.title))

        #expect(connections.urls.map(\.absoluteString) == ["https://camera-lab.invalid:8123"])
        await #expect(driver.waitUntil { driver.presented == nil })
    }

    @Test func returnConnects() async throws {
        let connections = Connections()
        let driver = await present(connections, initialURL: "http://homeassistant.invalid:8123")
        defer { close(driver) }

        await driver.pressReturn()

        #expect(connections.urls.map(\.absoluteString) == ["http://homeassistant.invalid:8123"])
        await #expect(driver.waitUntil { driver.presented == nil })
    }

    @Test func anEmptyAddressDoesNothing() async throws {
        let connections = Connections()
        let driver = await present(connections, initialURL: "   ")
        defer { close(driver) }

        await #expect(driver.tapButton(titled: L10n.Onboarding.ManualUrlEntry.PrimaryAction.title))

        #expect(connections.urls.isEmpty)
        #expect(driver.presented != nil)
        #expect(driver.alert == nil)
    }

    @Test func anAddressThatIsNotAURLIsExplained() async throws {
        let connections = Connections()
        let driver = await present(connections, initialURL: "http://[not-an-address")
        defer { close(driver) }

        await #expect(driver.tapButton(titled: L10n.Onboarding.ManualUrlEntry.PrimaryAction.title))

        await #expect(driver.waitUntil { driver.alert != nil })
        #expect(driver.alert?.title == L10n.Onboarding.ManualSetup.InputError.title)
        #expect(connections.urls.isEmpty)
    }

    @Test func closingLeavesWithoutConnecting() async throws {
        let connections = Connections()
        let driver = await present(connections, initialURL: "http://127.0.0.1:9")
        defer { close(driver) }

        #expect(driver.barButtons.count == 1)
        await driver.tapBarButton(0)

        await #expect(driver.waitUntil { driver.presented == nil })
        #expect(connections.urls.isEmpty)
    }
}
