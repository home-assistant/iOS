#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import Testing

/// What a device's page asks the server for, by the integrations the device comes from, and what
/// its actions send: nothing that takes a device away before the question is answered.
@MainActor
struct IntegrationDeviceElementsModelTests {
    private let strings = DashboardIntegrationsStrings()

    private func model(
        _ device: ConfigDevice,
        domains: [String],
        host: DashboardPanelsPreviewHost? = nil
    ) async -> IntegrationDeviceElementsModel<DashboardPanelsPreviewHost> {
        let model = IntegrationDeviceElementsModel(
            host: host ?? DashboardIntegrationsPreviewFixtures.host(),
            device: device,
            domains: domains
        )
        // The model reads as it is made; the test waits for that to end.
        for _ in 0 ..< 200 where !model.isLoaded {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return model
    }

    private var plug: ConfigDevice {
        ConfigDevice(id: "zha-plug", name: "Plug", connections: [["zigbee", DashboardZHAPreviewFixtures.plugIEEE]])
    }

    private var zwaveDevice: ConfigDevice {
        ConfigDevice(id: "zwave-5", name: "Switch", configEntries: [DashboardZWaveJSPreviewFixtures.entryId])
    }

    @Test func aZigbeeDeviceIsAskedForByItsAddress() async {
        let model = await model(plug, domains: ["zha", "hue"])
        #expect(model.host.integrationsServer.requests == [.zha(.device(ieee: DashboardZHAPreviewFixtures.plugIEEE))])
        #expect(model.zha?.ieee == DashboardZHAPreviewFixtures.plugIEEE)
        let blocks = model.blocks(strings: strings) { _ in "now" }
        #expect(blocks.map(\.id) == [.zha])
        #expect(blocks.first?.rows.contains(IntegrationDeviceInfoRow(label: "Last seen", value: "now")) == true)
    }

    @Test func aDeviceWithoutAZigbeeAddressAsksNothing() async {
        let model = await model(ConfigDevice(id: "d", name: "Lamp"), domains: ["zha"])
        #expect(model.host.integrationsServer.requests.isEmpty)
        #expect(model.blocks(strings: strings) { $0 }.isEmpty)
    }

    @Test func aZWaveDeviceIsAskedForThroughItsEntry() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.nodeStatus = ["node_id": 5, "ready": true, "status": 4, "is_secure": false]
        host.integrationsServer.zwaveJS.nodeAlerts = [
            "is_embedded": false, "comments": [["level": "warning", "text": "Update the firmware."]],
        ]
        let model = await model(zwaveDevice, domains: ["zwave_js"], host: host)
        let entryId = DashboardZWaveJSPreviewFixtures.entryId
        #expect(host.integrationsServer.requests == [
            .common(.configEntries(domain: "zwave_js")), .zwaveJS(.provisioningEntries(entryId: entryId)),
            .zwaveJS(.nodeStatus(deviceId: "zwave-5")), .zwaveJS(.nodeAlerts(deviceId: "zwave-5")),
        ])
        #expect(model.zwaveJS?.node?.nodeId == 5)
        // The fixture's SmartStart entry for this device was included: it is a node like any other.
        #expect(model.zwaveJS?.provisioningEntry?.nodeId == 5)
        let block = model.blocks(strings: strings) { $0 }.first
        #expect(block?.alerts.map(\.text) == [strings.zwaveJS.deviceInfoCustomDeviceConfig, "Update the firmware."])
        #expect(block?.actions.map(\.id) == [
            "zwave_js.device_config", "zwave_js.reinterview_device", "zwave_js.refresh_values",
            "zwave_js.rebuild_routes", "zwave_js.node_statistics", "zwave_js.remove",
        ])
    }

    @Test func theZWaveControllerIsAskedWhetherItReachesLongRange() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.nodeStatus = [
            "node_id": 1, "ready": true, "status": 4, "is_controller_node": true,
        ]
        let model = await model(zwaveDevice, domains: ["zwave_js"], host: host)
        #expect(
            host.integrationsServer.requests.last
                == .zwaveJS(.networkStatus(entryId: DashboardZWaveJSPreviewFixtures.entryId))
        )
        #expect(
            model.blocks(strings: strings) { $0 }.first?.actions.map(\.id)
                == ["zwave_js.add_node", "zwave_js.device_config", "zwave_js.hard_reset_controller"]
        )
    }

    @Test func aDeviceOfAnotherZWaveNetworkGetsNothing() async {
        let device = ConfigDevice(id: "zwave-9", name: "Switch", configEntries: ["another"])
        let model = await model(device, domains: ["zwave_js"])
        #expect(model.host.integrationsServer.requests == [.common(.configEntries(domain: "zwave_js"))])
        #expect(model.blocks(strings: strings) { $0 }.isEmpty)
    }

    @Test func aMatterNodeIsAskedForUnlessItIsBridged() async {
        let node = await model(ConfigDevice(id: "matter-1", name: "Bulb"), domains: ["matter"])
        #expect(node.host.integrationsServer.requests == [.matter(.nodeDiagnostics(deviceId: "matter-1"))])
        #expect(node.blocks(strings: strings) { $0 }.first?.actions.last?.id == "matter.ping_device")
        let bridgedDevice = ConfigDevice(id: "matter-2", name: "Bulb", viaDeviceId: "bridge")
        let bridged = await model(bridgedDevice, domains: ["matter"])
        #expect(bridged.host.integrationsServer.requests.isEmpty)
        #expect(bridged.blocks(strings: strings) { $0 }.isEmpty)
    }

    @Test func anMQTTDeviceAsksNothingUntilItsInformationIsOpened() async throws {
        let model = await model(ConfigDevice(id: "mqtt-1", name: "Sensor"), domains: ["mqtt"])
        #expect(model.host.integrationsServer.requests.isEmpty)
        let action = try #require(model.blocks(strings: strings) { $0 }.first?.actions.first)
        #expect(model.presenter == nil)
        model.perform(action, strings: strings) {}
        #expect(model.sheet == .mqttDebugInfo)
        // The row that was chosen is the one that presents.
        #expect(model.presenter == "mqtt.debug_info")
    }

    @Test func removingAZigbeeDeviceAsksFirstAndThenLeavesThePage() async throws {
        let model = await model(plug, domains: ["zha"])
        let remove = try #require(model.blocks(strings: strings) { $0 }.first?.actions.last)
        var hasLeft = false
        model.perform(remove, strings: strings) { hasLeft = true }
        #expect(model.presenter == "zha.remove")
        let question = try #require(model.confirmation)
        #expect(question.title == "Remove device")
        #expect(question.text == "This device will be permanently removed from the Zigbee network.")
        #expect(question.confirm == "Remove")
        #expect(question.isDestructive)
        // Nothing was sent yet.
        #expect(model.host.integrationsServer.requests.count == 1)
        await question.action()
        #expect(
            model.host.integrationsServer.requests.last
                == .zha(.removeDevice(ieee: DashboardZHAPreviewFixtures.plugIEEE))
        )
        #expect(hasLeft)
    }

    @Test func aRefusedRemovalIsSaidAndThePageStays() async throws {
        let model = await model(plug, domains: ["zha"])
        let remove = try #require(model.blocks(strings: strings) { $0 }.first?.actions.last)
        var hasLeft = false
        model.perform(remove, strings: strings) { hasLeft = true }
        model.host.integrationsServer.refusal = DashboardPanelError(message: "Not allowed")
        await model.confirmation?.action()
        #expect(model.error == "Not allowed")
        #expect(!hasLeft)
    }

    @Test func aDeviceSmartStartWaitsForIsTakenOffTheListAfterAsking() async throws {
        let waiting = DashboardZWaveJSPreviewFixtures.provisioningEntries[0]
        let dsk = try #require(waiting["dsk"]?.stringValue)
        let host = DashboardIntegrationsPreviewFixtures.host()
        let model = await model(zwaveDevice, domains: ["zwave_js"], host: host)
        let action = IntegrationDeviceBlockAction(
            id: "zwave_js.unprovision",
            title: "Remove",
            symbol: .trash,
            isWarning: true,
            kind: .unprovisionZWaveDevice(entryId: DashboardZWaveJSPreviewFixtures.entryId, dsk: dsk)
        )
        model.perform(action, strings: strings) {}
        let question = try #require(model.confirmation)
        #expect(question.title == "Remove device?")
        let sent = host.integrationsServer.requests.count
        await question.action()
        #expect(host.integrationsServer.requests[sent] == .zwaveJS(.unprovisionSmartStartNode(
            entryId: DashboardZWaveJSPreviewFixtures.entryId,
            dsk: dsk,
            nodeId: nil
        )))
        #expect(host.integrationsServer.zwaveJS.provisioningEntries.count == 2)
    }

    @Test func aLinkIsTheRowsToFollow() async throws {
        let model = await model(plug, domains: ["zha"])
        let manage = try #require(model.blocks(strings: strings) { $0 }.first?.actions.first { $0.id == "zha.manage" })
        model.perform(manage, strings: strings) {}
        #expect(model.presenter == nil)
        #expect(model.sheet == nil)
        #expect(model.confirmation == nil)
    }

    @Test func aDevicesLockIsFoundAmongItsEntities() async {
        var hass = DashboardIntegrationsPreviewFixtures.hass
        for id in ["lock.front_door", "event.front_door_alarm", "sensor.front_door_battery"] {
            hass.entities[id] = DashboardEntityRegistryEntry(entityId: id, deviceId: "matter-lock", platform: "matter")
        }
        let context = DashboardContext(hass: hass, describer: DashboardPreviewFixtures.describer)
        let host = DashboardPanelsPreviewHost(context: context)
        let lock = await model(ConfigDevice(id: "matter-lock", name: "Front door"), domains: ["matter"], host: host)
        #expect(lock.hasLock)
        #expect(lock.lockEntities?.lock == "lock.front_door")
        #expect(lock.lockEntities?.events == ["event.front_door_alarm"])
        // "Manage access" opens the lock's users, by its entity.
        let manage = lock.blocks(strings: strings) { $0 }.first?.actions.first { $0.id == "matter.manage_lock" }
        #expect(manage?.kind == .sheet(.matterManageLock(entityId: "lock.front_door")))
        let bulb = await model(ConfigDevice(id: "matter-1", name: "Bulb"), domains: ["matter"], host: host)
        #expect(!bulb.hasLock)
        #expect(bulb.lockEntities == nil)
    }
}
#endif
