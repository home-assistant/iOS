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
