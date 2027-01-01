// swiftformat:disable hoistAwait hoistTry
#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Uses the Serial panel as a person would: what it says of the ports, and where its rows lead.
@Suite(.serialized, .sharedState)
@MainActor
struct SerialDashboardPageTests {
    private func driver(_ host: DashboardPanelsPreviewHost? = nil) -> IntegrationPageDriver {
        IntegrationPageDriver(host: host) { host in
            NavigationStack {
                SerialRouteView(route: .dashboard, host: host)
            }
        }
    }

    @Test func thePortsAndWhoUsesThemAreRead() async {
        let driver = driver()
        defer { driver.screen.close() }

        #expect(await driver.says("2/5 connected ports in use · 1 disconnected"))
        #expect(await driver.says("S/N: 9e2adbd75b8beb11"))
        #expect(await driver.says("Silicon Labs Multiprotocol (not running)"))
        #expect(driver.requests.contains(.serial(.ports)))
    }

    @Test func aPortOpensItsInformation() async {
        let driver = driver()
        defer { driver.screen.close() }

        #expect(await driver.tap("CP2102N USB to UART Bridge Controller"))

        #expect(
            await driver.screen
                .waitUntil(timeout: 20) { driver.screen.window.rootViewController?.presentedViewController != nil }
        )
    }

    /// What was discovered on a port goes on with the flow the server already runs.
    @Test func aDiscoveredDeviceIsSetUp() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.serial.ports = [[
            "device": "/dev/ttyACM0", "description": "Z-Stick 7", "vid": "0658", "present": true,
            "matching_integrations": ["zwave_js"], "consumers": [],
            "discovery_flows": [["flow_id": "serial-zwave", "domain": "zwave_js"]],
        ]]
        let driver = driver(host)
        defer { driver.screen.close() }

        #expect(await driver.tap("Discovered by"))

        #expect(
            await driver.screen
                .waitUntil(timeout: 20) { driver.screen.window.rootViewController?.presentedViewController != nil }
        )
    }

    private func readings(_ driver: IntegrationPageDriver) -> Int {
        driver.requests.filter { $0 == .serial(.ports) }.count
    }

    @Test func thePortsAreReadAgain() async {
        let driver = driver()
        defer { driver.screen.close() }
        #expect(await driver.says("2/5 connected ports in use"))
        #expect(readings(driver) == 1)

        #expect(await driver.screen.tapBarButton(titled: FrontendStrings.uiCommonRefresh))
        #expect(await driver.screen.waitUntil { readings(driver) == 2 })

        #expect(await driver.screen.pullToRefresh())
        #expect(await driver.screen.waitUntil { readings(driver) == 3 })
    }

    /// Once the set-up of what was found on a port is left, the ports are read again: it may use one now.
    @Test func thePortsAreReadAgainOnceAFlowIsLeft() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.serial.ports = [[
            "device": "/dev/ttyACM0", "present": true, "consumers": [],
            "discovery_flows": [["flow_id": "serial-zwave", "domain": "zwave_js"]],
        ]]
        let driver = driver(host)
        defer { driver.screen.close() }
        #expect(await driver.tap("Discovered by"))
        #expect(await driver.screen.waitUntil { driver.screen.presented != nil })

        #expect(await driver.screen.tapBarButton(titled: L10n.cancelLabel))
        #expect(await driver.screen.waitUntil { driver.screen.presented == nil && readings(driver) == 2 })
    }

    @Test func aPortIsCopiedAndSaidToBe() async throws {
        let port = try #require(SerialPort.list(from: [["device": "/dev/ttyUSB0", "consumers": []]]).first)
        let driver = IntegrationPageDriver { _ in NavigationStack { SerialPortInfoView(port: port) } }
        defer { driver.screen.close() }
        #expect(await driver.says("/dev/ttyUSB0"))

        #expect(await driver.screen.tapBarButton(titled: FrontendStrings.uiCommonCopy))
        #expect(await driver.says(FrontendStrings.uiCommonCopiedClipboard))
        #expect(UIPasteboard.general.string == SerialPortInfoText.json(port))
        // It goes by itself.
        var isSaid = true
        for _ in 0 ..< 100 where isSaid {
            try await Task.sleep(for: .milliseconds(100))
            isSaid = await driver.screen.accessibilityLabels().contains(FrontendStrings.uiCommonCopiedClipboard)
        }
        #expect(!isSaid)
    }

    /// What uses a port is said by its title when it is nothing the app knows, and leads nowhere.
    @Test func whatTheAppDoesNotKnowIsSaid() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.serial.ports = [[
            "device": "/dev/ttyUSB0", "present": true,
            "consumers": [["kind": "made_up", "title": "Something else", "active": true]],
        ]]
        let driver = driver(host)
        defer { driver.screen.close() }
        #expect(await driver.says("Something else"))
    }

    @Test func anAppsIconIsTheOneTheServerHas() async throws {
        let picture = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: picture) }
        let size = CGSize(width: 24, height: 24)
        try UIGraphicsImageRenderer(size: size).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }.write(to: picture)
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.addresses[AppConstants.ServerPaths.appIcon(slug: "core_mosquitto")] = picture
        let driver = IntegrationPageDriver(host: host) { host in
            SerialAppIcon(host: host, slug: "core_mosquitto", size: 200)
        }
        defer { driver.screen.close() }

        #expect(await driver.screen.waitUntil(timeout: 20) { Self.isRed(driver.screen.window) })
    }

    /// Whether the middle of a window is red.
    private static func isRed(_ window: UIWindow) -> Bool {
        var pixel: [UInt8] = [0, 0, 0, 0]
        guard let context = CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return false
        }
        context.translateBy(x: -window.bounds.midX, y: -window.bounds.midY)
        window.layer.render(in: context)
        return pixel[0] > 200 && pixel[1] < 80 && pixel[2] < 80
    }

    /// A port Modbus talks over says so; without Modbus nothing is asked of it.
    @Test func modbusSaysWhichPortsItUses() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.serial.ports = [["device": "/dev/ttyUSB1", "present": true, "consumers": []]]
        let driver = driver(host)
        defer { driver.screen.close() }
        #expect(await driver.says(FrontendStrings.uiPanelConfigSerialUsedByModbus))

        var hass = DashboardIntegrationsPreviewFixtures.hass
        hass.components.remove("modbus")
        let other = self.driver(DashboardPanelsPreviewHost(context: DashboardContext(hass: hass)))
        defer { other.screen.close() }
        #expect(await other.says(FrontendStrings.uiPanelConfigSerialStatusDisconnected))
        #expect(!other.requests.contains(.modbus(.connections)))
    }

    @Test func aPortIsCopiedAsTheServerSentIt() throws {
        let port = try #require(SerialPort.list(from: [[
            "device": "/dev/ttyUSB0", "vid": "10C4", "present": true, "consumers": [],
        ]]).first)
        #expect(SerialPortInfoText.json(port) == """
        {
          "consumers" : [

          ],
          "device" : "/dev/ttyUSB0",
          "present" : true,
          "vid" : "10C4"
        }
        """)
    }

    /// Every field the kit lists has a name of its own.
    @Test func everyFieldIsNamed() {
        let titles = SerialPortField.allCases.map(\.title)
        #expect(Set(titles).count == SerialPortField.allCases.count)
        #expect(!titles.contains(""))
    }
}
#endif
