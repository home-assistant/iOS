#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import Testing

/// What each integration adds to a device's page, built from what the server says in the
/// frontend's types (`ha-device-info-*`, `device-actions.ts`).
@MainActor
struct IntegrationDeviceBlockTests {
    private let strings = DashboardIntegrationsStrings()

    private func pairs(_ block: IntegrationDeviceBlock) -> [String] {
        block.rows.map { "\($0.label): \($0.value)" }
    }

    // MARK: Zigbee

    @Test func aZigbeeRouterSaysWhatItIsAndOffersItsActions() throws {
        let server = DashboardZHAPreviewServer()
        let answer = try server.answer(.device(ieee: DashboardZHAPreviewFixtures.plugIEEE)).get()
        let device = try #require(ZHADevice(value: answer))
        let block = IntegrationDeviceBlock.zha(device, lastSeen: "2 minutes ago", strings: strings.zha)
        #expect(block.id == .zha)
        #expect(block.title == "Zigbee info")
        #expect(pairs(block) == [
            "NWK: 0x1a2b", "Device type: Router", "LQI: \(Int(device.lqi ?? 0))", "RSSI: \(Int(device.rssi ?? 0))",
            "Last seen: 2 minutes ago", "Power source: Mains", "Quirk: zigpy.device.Device",
        ])
        #expect(block.actions.map(\.title) == [
            "Reconfigure", "Add devices via this device", "Manage Zigbee device", "View network", "Remove",
        ])
        #expect(block.actions.map(\.kind) == [
            .sheet(.zhaReconfigure(device)),
            .link(address: "/config/zha/add/\(device.ieee)"),
            .link(address: "/config/zha/device/\(device.ieee)/clusters"),
            .link(address: "/config/zha/visualization/\(device.deviceRegistryId ?? "")"),
            .removeZHADevice(ieee: device.ieee),
        ])
        #expect(block.actions.filter(\.isWarning).map(\.id) == ["zha.remove"])
    }

    @Test func whatAZigbeeDeviceDoesNotReportIsUnknown() {
        let device = ZHADevice(ieee: "00:11", name: "Sensor", nwk: 4, lqi: 0, deviceType: .endDevice)
        let block = IntegrationDeviceBlock.zha(device, lastSeen: nil, strings: strings.zha)
        #expect(pairs(block) == [
            "NWK: 0x0004", "Device type: End device", "LQI: Unknown", "RSSI: Unknown", "Last seen: Unknown",
            "Power source: Unknown",
        ])
    }

    @Test func aGreenPowerDeviceGoesByItsSourceIdOrItsAddress() {
        let addressed = ZHADevice(ieee: "00:22", name: "Switch", deviceType: .greenPower, signature: ["src_id": 0x1234])
        #expect(pairs(.zha(addressed, lastSeen: nil, strings: strings.zha)).first == "Source ID: 0x00001234")
        let plain = ZHADevice(ieee: "00:22", name: "Switch", deviceType: .greenPower)
        let block = IntegrationDeviceBlock.zha(plain, lastSeen: nil, strings: strings.zha)
        #expect(pairs(block).first == "IEEE: 00:22")
        #expect(block.actions.map(\.title) == ["Remove"])
    }

    // MARK: Z-Wave

    private func zwave(
        node: ZWaveJSNode?,
        provisioning: ZWaveJSProvisioningEntry? = nil,
        alerts: ZWaveJSNodeAlerts? = nil,
        hasMultipleEntries: Bool = false,
        hasLock: Bool = false
    ) -> IntegrationDeviceBlock {
        .zwaveJS(
            IntegrationZWaveJSDeviceState(
                entryId: "01ZW",
                entryTitle: "Z-Wave JS",
                hasMultipleEntries: hasMultipleEntries,
                node: node,
                provisioningEntry: provisioning,
                alerts: alerts,
                supportsLongRange: true
            ),
            deviceId: "dev-1",
            hasLock: hasLock,
            strings: strings.zwaveJS,
            shared: strings
        )
    }

    @Test func aZWaveNodeSaysWhatItIsAndOffersItsDialogs() {
        let node = ZWaveJSNode(nodeId: 12, zwavePlusVersion: 2, highestSecurityClass: .s2Authenticated)
        let block = zwave(node: node, hasMultipleEntries: true, hasLock: true)
        #expect(block.title == "Z-Wave info")
        #expect(pairs(block) == [
            "Source: Z-Wave JS", "ID: 12", "Ready: Yes", "Highest security: S2 Authenticated", "Z-Wave Plus: Version 2",
        ])
        // The lock's credentials and the firmware update have no native version: they are left out.
        #expect(block.actions.map(\.title) == [
            "Configure", "Re-interview", "Refresh values", "Rebuild routes", "Statistics", "Remove",
        ])
        #expect(block.actions.map(\.kind) == [
            .link(address: "/config/zwave_js/node_config/dev-1?config_entry=01ZW"),
            .sheet(.zwaveReinterview), .sheet(.zwaveRefreshValues), .sheet(.zwaveRebuildRoutes),
            .sheet(.zwaveStatistics), .sheet(.zwaveRemove(entryId: "01ZW")),
        ])
        #expect(block.actions.last?.isWarning == true)
    }

    @Test func aZWaveNodesSecurityFallsBackAsTheFrontendDoes() {
        let insecure = ZWaveJSNode(nodeId: 3, isReady: false, isSecure: false)
        #expect(pairs(zwave(node: insecure)) == ["ID: 3", "Ready: No", "Highest security: None", "Z-Wave Plus: No"])
        let unknown = ZWaveJSNode(nodeId: 3)
        #expect(pairs(zwave(node: unknown))[2] == "Highest security: Unknown")
    }

    @Test func theZWaveControllerSaysItsIdAndOffersTheNetworksDialogs() {
        let block = zwave(node: ZWaveJSNode(nodeId: 1, isControllerNode: true))
        #expect(pairs(block) == ["ID: 1"])
        #expect(block.actions.map(\.title) == ["Add device", "Configure", "Factory reset"])
        #expect(block.actions.first?.kind == .sheet(.zwaveAddNode(entryId: "01ZW", longRangeSupported: true)))
        #expect(block.actions.last?.kind == .sheet(.zwaveHardReset(entryId: "01ZW")))
    }

    @Test func aDeviceSmartStartWaitsForIsOnlyRemovedFromItsList() {
        let waiting = ZWaveJSProvisioningEntry(dsk: "12345-54321", deviceId: "dev-1")
        let block = zwave(node: nil, provisioning: waiting)
        #expect(block.rows.isEmpty)
        #expect(block.actions.map(\.kind) == [.unprovisionZWaveDevice(entryId: "01ZW", dsk: "12345-54321")])
        #expect(block.actions.map(\.title) == ["Remove"])
        // Once it is included it is a node like any other.
        let included = ZWaveJSProvisioningEntry(dsk: "12345-54321", nodeId: 12, deviceId: "dev-1")
        #expect(zwave(node: ZWaveJSNode(nodeId: 12), provisioning: included).actions.count == 6)
    }

    @Test func aZWaveDevicesAlertsComeBeforeWhatItIs() {
        let alerts = ZWaveJSNodeAlerts(
            comments: [
                ZWaveJSNodeComment(level: .warning, text: "Needs firmware 1.3"),
                ZWaveJSNodeComment(level: .error, text: "Broken"), ZWaveJSNodeComment(level: .unknown, text: "New"),
            ],
            isEmbedded: false
        )
        let block = zwave(node: ZWaveJSNode(nodeId: 12), alerts: alerts)
        #expect(block.alerts.map(\.level) == [.info, .warning, .error, .info])
        #expect(block.alerts.first?.text == strings.zwaveJS.deviceInfoCustomDeviceConfig)
        #expect(zwave(node: nil).isEmpty)
    }

    // MARK: Matter

    @Test func aMatterNodeSaysWhatItIsAndOffersItsDialogs() {
        let diagnostics = MatterNodeDiagnostics(value: DashboardMatterPreviewFixtures.diagnostics)
        let block = IntegrationDeviceBlock.matter(
            diagnostics,
            isBridged: false,
            isThreadLoaded: true,
            lockEntityId: "lock.front_door",
            strings: strings.matter
        )
        #expect(block.title == "Matter info")
        #expect(pairs(block) == [
            "Node ID: 12", "Network type: Thread", "Device type: Routing end device", "Network name: MyHome",
            "MAC address: 1e:2b:3a:4d:5e:6f", "IP address(es): fd12:3456:789a:1::c8\nfe80::1c2b:3aff:fe4d:5e6f",
        ])
        #expect(block.actions.map(\.title) == [
            "Share device", "Manage fabrics", "Re-interview device", "View Thread network", "Manage access",
            "Ping device",
        ])
        #expect(block.actions.map(\.kind) == [
            .sheet(.matterOpenCommissioningWindow), .sheet(.matterManageFabrics), .sheet(.matterReinterview),
            .link(address: "/config/thread"), .sheet(.matterManageLock(entityId: "lock.front_door")),
            .sheet(.matterPing),
        ])
    }

    @Test func aMatterNodeThatHasNotAnsweredIsOnlyPinged() {
        let block = IntegrationDeviceBlock.matter(
            nil,
            isBridged: false,
            isThreadLoaded: true,
            lockEntityId: nil,
            strings: strings.matter
        )
        #expect(block.rows.isEmpty)
        #expect(block.actions.map(\.title) == ["Ping device"])
        // An unavailable node on Wi-Fi: no dialogs that need it, no Thread network.
        let offline = MatterNodeDiagnostics(nodeId: 4, networkType: .wifi, nodeType: .endDevice)
        let offlineBlock = IntegrationDeviceBlock.matter(
            offline,
            isBridged: false,
            isThreadLoaded: true,
            lockEntityId: nil,
            strings: strings.matter
        )
        #expect(offlineBlock.actions.map(\.title) == ["Ping device"])
        #expect(pairs(offlineBlock) == [
            "Node ID: 4", "Network type: Wi-Fi", "Device type: End device", "IP address(es): ",
        ])
    }

    @Test func aBridgedMatterDeviceGetsNothing() {
        let diagnostics = MatterNodeDiagnostics(value: DashboardMatterPreviewFixtures.diagnostics)
        let block = IntegrationDeviceBlock.matter(
            diagnostics,
            isBridged: true,
            isThreadLoaded: true,
            lockEntityId: "lock.front_door",
            strings: strings.matter
        )
        #expect(block.isEmpty)
    }

    // MARK: MQTT

    @Test func anMQTTDeviceOffersItsDebugInformation() {
        let block = IntegrationDeviceBlock.mqtt(strings: strings.mqtt)
        #expect(block.title == "MQTT")
        #expect(block.actions.map(\.title) == ["MQTT Info"])
        #expect(block.actions.map(\.kind) == [.sheet(.mqttDebugInfo)])
    }

    @Test func everySheetHasANameOfItsOwn() {
        let sheets: [IntegrationDeviceSheet] = [
            .zhaReconfigure(ZHADevice(ieee: "00:11", name: "Plug")),
            .zwaveAddNode(entryId: "e", longRangeSupported: false), .zwaveReinterview, .zwaveRefreshValues,
            .zwaveRebuildRoutes, .zwaveStatistics, .zwaveRemove(entryId: "e"), .zwaveHardReset(entryId: "e"),
            .matterOpenCommissioningWindow, .matterManageFabrics, .matterReinterview, .matterPing,
            .matterManageLock(entityId: "lock.front_door"), .mqttDebugInfo,
        ]
        #expect(Set(sheets.map(\.id)).count == sheets.count)
    }
}
#endif
