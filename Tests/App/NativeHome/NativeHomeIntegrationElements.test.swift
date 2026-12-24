import Foundation
import HADashboardKit
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// What the integrations' panels add to an integration's page and to a device's page, as the app
/// hands it to the settings' pages: for an administrator, leading to addresses the app draws, and
/// sending nothing the panels' hidden App Intent does not send.
///
/// `.sharedState`: the view model reads the server from the shared `Current` the stub server is
/// installed in.
@Suite(.sharedState)
@MainActor
struct NativeHomeIntegrationElementsTests {
    private func elements(of viewModel: NativeHomeViewModel) async -> DashboardIntegrationElements? {
        var found: DashboardIntegrationElements?
        let driver = await SwiftUIScreenDriver.show(
            ElementsProbe { found = $0 }.modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { found != nil }
        return found
    }

    @Test func theSettingsPagesGetTheIntegrationsParts() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let elements = try await #require(elements(of: viewModel))

        // A protocol's page offers "Add device" whether or not it is set up; an integration with
        // neither a panel nor a network gets nothing.
        #expect(elements.integrationPage("zha", []) != nil)
        #expect(elements.integrationPage("hue", []) == nil)
        // An entry is configured in its integration's panel, by the frontend's address.
        let entry = ConfigEntry(entryId: "01jentry", domain: "zwave_js", title: "Z-Wave")
        #expect(elements.entryPanelAddress(entry) == "/config/zwave_js/dashboard?config_entry=01jentry")
        #expect(elements.entryPanelAddress(ConfigEntry(entryId: "hue", domain: "hue", title: "Hue")) == nil)
        // A device's page gets what its integrations say of it.
        #expect(elements.devicePage(ConfigDevice(id: "abc123"), ["hue", "zwave_js"]) != nil)
        #expect(elements.devicePage(ConfigDevice(id: "abc123"), ["hue"]) == nil)
    }

    @Test func nobodyButAnAdministratorGetsThem() async throws {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: false)
        ).loadedViewModel()
        let elements = try await #require(elements(of: viewModel))

        #expect(elements.integrationPage("zha", []) == nil)
        #expect(elements.entryPanelAddress(ConfigEntry(entryId: "e", domain: "zwave_js", title: "Z-Wave")) == nil)
        #expect(elements.devicePage(ConfigDevice(id: "abc123"), ["zwave_js"]) == nil)
    }

    /// Where the entry points lead is a page the app draws, with the entry or the device in the
    /// address. LoRaWAN's and the serial ports' panels have no native version: the row says so.
    @Test func whereTheEntryPointsLeadIsAPageOfTheApps() throws {
        let components: Set<String> = [
            "zha", "zwave_js", "matter", "thread", "bluetooth", "mqtt", "modbus", "radio_frequency", "infrared",
        ]
        var addresses: [String] = []
        for domain in components.sorted() {
            let panel = IntegrationConfigPanel.pageAddress(forDomain: domain, components: components)
            try addresses.append(#require(panel))
            let entry = ConfigEntry(entryId: "01jentry", domain: domain, title: domain)
            try addresses.append(#require(IntegrationConfigPanel.entryAddress(for: entry)))
        }
        addresses += [IntegrationAddDevice.zha, .matter, .zwaveJS(entryId: "01jentry")].compactMap(\.address)
        let zigbee = ZHADevice(ieee: "00:0d:6f:00:0a:90:69:e7", name: "Plug", deviceRegistryId: "abc123")
        addresses += [ZHADeviceAction.add, .manage, .viewNetwork].compactMap { $0.address(for: zigbee) }
        let nodeConfig = ZWaveJSDeviceAction.deviceConfig.address(deviceId: "abc123", entryId: "01jentry")
        try addresses.append(#require(nodeConfig))
        addresses.append("/config/thread")
        #expect(addresses.count == 26)
        for address in addresses {
            let page = NativeSettingsPage(address: address, loadedComponents: components)
            #expect(page != nil, "\(address)")
            #expect(page.map { NativeSettingsPage(route: $0.route) } == page, "\(address)")
        }
        #expect(NativeSettingsPage(
            address: "/config/zwave_js/dashboard?config_entry=01jentry",
            loadedComponents: components
        ) == .integrations(.zwaveJS(.dashboard(configEntry: "01jentry"))))
        // The discovery panels are the system pages' own.
        for domain in ["dhcp", "ssdp", "zeroconf"] {
            let address = try #require(IntegrationConfigPanel.address(forDomain: domain))
            #expect(NativeSettingsPage(address: address, loadedComponents: [domain]) != nil, "\(address)")
        }
        for domain in ["lorawan", "usb"] {
            let address = try #require(IntegrationConfigPanel.address(forDomain: domain))
            #expect(NativeSettingsPage(address: address, loadedComponents: [domain]) == nil, "\(address)")
        }
    }

    /// What a device's page asks of the server for its integrations, and what its actions send
    /// themselves, goes through the panels' intent; what takes a device away is known as that.
    @Test func whatADevicesPageSendsIsWhatThePanelsIntentSends() throws {
        let ieee = "00:0d:6f:00:0a:90:69:e7"
        let reads: [IntegrationsServerRequest] = [
            .zha(.device(ieee: ieee)), .common(.configEntries(domain: "zwave_js")),
            .zwaveJS(.provisioningEntries(entryId: "01jentry")), .zwaveJS(.nodeStatus(deviceId: "abc123")),
            .zwaveJS(.nodeAlerts(deviceId: "abc123")), .zwaveJS(.networkStatus(entryId: "01jentry")),
            .matter(.nodeDiagnostics(deviceId: "abc123")),
            // A Matter lock's users: read, added by a PIN code, named.
            .matter(.lockInfo(entityId: "lock.front_door")), .matter(.lockUsers(entityId: "lock.front_door")),
            .matter(.setLockCredential(
                entityId: "lock.front_door",
                MatterLockCredentialParameters(credentialType: .pin, credentialData: "4821", userType: .disposableUser)
            )),
            .matter(.setLockUser(
                entityId: "lock.front_door",
                MatterLockUserParameters(userIndex: 4, userName: "Guest")
            )),
        ]
        let removals: [IntegrationsServerRequest] = [
            .zha(.removeDevice(ieee: ieee)),
            .zwaveJS(.unprovisionSmartStartNode(entryId: "01jentry", dsk: "12345-54321", nodeId: nil)),
            .matter(.clearLockUser(entityId: "lock.front_door", userIndex: 2)),
        ]
        for request in reads + removals {
            let sent = try #require(request.sent)
            let command = try #require(DashboardServerCommand(rawValue: sent.name), "\(sent.name)")
            let fields = try #require(sent.fields as? [String: Any])
            #expect(IntegrationsAppIntent.allows(command, fields: fields), "\(sent.name)")
            #expect(request.isDestructive == removals.contains(request), "\(sent.name)")
        }
        // A device SmartStart waits for is named by its key, which is in no log.
        #expect(IntegrationsAppIntent.unloggedCommands.contains(.zwaveUnprovisionSmartStartNode))
        #expect(IntegrationsAppIntent.unloggedCommands.contains(.callService))
        // A Z-Wave device's statistics are followed, as the panels' other subscriptions are.
        #expect(DashboardServerClient.integrationsSubscriptions.contains(.zwaveNodeStatistics))
    }

    /// Reads what the integrations add from where a settings page would.
    private struct ElementsProbe: View {
        @Environment(\.dashboardIntegrationElements) private var elements
        let found: (DashboardIntegrationElements) -> Void

        var body: some View {
            Color.clear
                .onAppear { found(elements) }
        }
    }
}
