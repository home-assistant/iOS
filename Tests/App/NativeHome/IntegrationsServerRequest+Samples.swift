import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared

extension IntegrationsServerRequest {
    private static let attribute = ZHAAttributeAddress(
        ieee: "00:0d:6f:00:0a:90:69:e7",
        endpointId: 1,
        clusterId: 6,
        clusterType: "in",
        attribute: 0
    )

    private static let manufacturerAttribute = ZHAAttributeAddress(
        ieee: "00:0d:6f:00:0a:90:69:e7",
        endpointId: 1,
        clusterId: 64512,
        clusterType: "in",
        attribute: 2,
        manufacturer: 4476
    )

    private static let cluster = ZHACluster(name: "OnOff", clusterId: 6, endpointId: 1, type: "out")
    private static let member = ZHAGroupMember(ieee: "00:0d:6f:00:0a:90:69:e7", endpointId: 1)

    /// One of every request the Zigbee panel makes, with and without what each can leave out.
    static var zigbeeSamples: [IntegrationsServerRequest] {
        let ieee = "00:0d:6f:00:0a:90:69:e7"
        let requests: [ZHAServerRequest] = [
            .devices, .device(ieee: ieee), .bindableDevices(ieee: ieee), .groupableDevices,
            .bindDevices(sourceIEEE: ieee, targetIEEE: "00:0d:6f:00:0a:90:69:e8"),
            .unbindDevices(sourceIEEE: ieee, targetIEEE: "00:0d:6f:00:0a:90:69:e8"),
            .bindDeviceToGroup(ieee: ieee, groupId: 2, clusters: [cluster]),
            .unbindDeviceFromGroup(ieee: ieee, groupId: 2, clusters: [cluster]),
            .clusters(ieee: ieee),
            .clusterAttributes(ieee: ieee, endpointId: 1, clusterId: 6, clusterType: "in"),
            .clusterCommands(ieee: ieee, endpointId: 1, clusterId: 6, clusterType: "in"),
            .readAttribute(attribute), .readAttribute(manufacturerAttribute),
            .writeAttribute(attribute, value: "1"), .writeAttribute(manufacturerAttribute, value: "on"),
            .issueCommand(
                ieee: ieee,
                endpointId: 1,
                clusterId: 6,
                clusterType: "in",
                command: 2,
                commandType: "server",
                parameters: nil
            ),
            .issueCommand(
                ieee: ieee,
                endpointId: 1,
                clusterId: 8,
                clusterType: "in",
                command: 0,
                commandType: "server",
                parameters: ["level": 120, "transition_time": 5]
            ),
            .groups, .group(id: 2),
            .addGroup(name: "Lamps", id: nil, members: nil), .addGroup(name: "Lamps", id: 7, members: [member]),
            .removeGroups(ids: [2, 7]),
            .addGroupMembers(groupId: 2, members: [member]), .removeGroupMembers(groupId: 2, members: [member]),
            .configuration, .updateConfiguration(["zha_options": ["enable_identify_on_join": true]]),
            .networkSettings, .createNetworkBackup, .networkBackups,
            .restoreNetworkBackup(backup: ["backup_time": "2026-12-01T10:00:00+00:00"], forceWriteEUI64: false),
            .changeChannel(15), .changeChannel(nil),
            .refreshTopology, .removeDevice(ieee: ieee),
        ]
        return requests.map(IntegrationsServerRequest.zha)
    }

    /// One of every request the Z-Wave panel makes over the WebSocket.
    static var zwaveSamples: [IntegrationsServerRequest] {
        let entry = "01jentry", device = "dev1"
        let provisioning: HADashboardValue = ["dsk": "12345-67890", "securityClasses": [0, 1]]
        let requests: [ZWaveJSServerRequest] = [
            .networkStatus(entryId: entry), .networkStatusOfDevice(deviceId: device),
            .networkNeighbors(entryId: entry), .dataCollectionStatus(entryId: entry),
            .setDataCollectionPreference(entryId: entry, optedIn: true), .provisioningEntries(entryId: entry),
            .stopInclusion(entryId: entry), .stopExclusion(entryId: entry),
            .grantSecurityClasses(
                entryId: entry,
                securityClasses: [.s2Authenticated, .s0Legacy],
                clientSideAuth: true
            ),
            .grantSecurityClasses(entryId: entry, securityClasses: [], clientSideAuth: nil),
            .tryParseDSKFromQRCode(entryId: entry, qrCodeString: "900112345"),
            .validateDSKAndEnterPIN(entryId: entry, pin: "12345"), .validateDSKAndEnterPIN(entryId: entry, pin: nil),
            .supportsFeature(entryId: entry, feature: .smartStart),
            .parseQRCode(entryId: entry, qrCodeString: "900112345"),
            .lookupDevice(entryId: entry, manufacturerId: 134, productType: 3, productId: 100, applicationVersion: "1"),
            .lookupDevice(entryId: entry, manufacturerId: 134, productType: 3, productId: 100, applicationVersion: nil),
            .provisionSmartStartNode(
                entryId: entry,
                qrProvisioningInformation: provisioning,
                protocol: .zwaveLongRange,
                deviceName: "Plug",
                areaId: "kitchen"
            ),
            .provisionSmartStartNode(
                entryId: entry,
                qrProvisioningInformation: provisioning,
                protocol: nil,
                deviceName: nil,
                areaId: nil
            ),
            .unprovisionSmartStartNode(entryId: entry, dsk: "12345-67890", nodeId: nil),
            .unprovisionSmartStartNode(entryId: entry, dsk: nil, nodeId: 12),
            .nodeStatus(deviceId: device), .nodeCapabilities(deviceId: device), .nodeMetadata(deviceId: device),
            .nodeAlerts(deviceId: device), .configParameters(deviceId: device),
            .setConfigParameter(deviceId: device, property: 3, endpoint: 0, value: 1, propertyKey: 255),
            .setConfigParameter(deviceId: device, property: 3, endpoint: 0, value: 1, propertyKey: nil),
            .setRawConfigParameter(deviceId: device, property: 3, value: 1, valueSize: 2, valueFormat: 0),
            .rawConfigParameter(deviceId: device, property: 3),
            .invokeCCApi(
                deviceId: device,
                commandClass: 99,
                endpoint: 0,
                methodName: "setUserCode",
                parameters: [1, "1234"],
                waitForResult: true
            ),
            .invokeCCApi(
                deviceId: device,
                commandClass: 99,
                endpoint: nil,
                methodName: "getUsersCount",
                parameters: [],
                waitForResult: nil
            ),
            .refreshNodeValues(deviceId: device), .refreshNodeCCValues(deviceId: device, commandClassId: 37),
            .rebuildNodeRoutes(deviceId: device), .beginRebuildingRoutes(entryId: entry),
            .stopRebuildingRoutes(entryId: entry), .isNodeFirmwareUpdateInProgress(deviceId: device),
            .isAnyOTAFirmwareUpdateInProgress(entryId: entry), .nodeFirmwareUpdateCapabilities(deviceId: device),
            .abortFirmwareUpdate(deviceId: device), .hardResetController(entryId: entry),
            .logConfig(entryId: entry), .setLogLevel(entryId: entry, level: .debug),
            .cancelSecureBootstrapS2(entryId: entry),
        ]
        return requests.map(IntegrationsServerRequest.zwaveJS)
    }

    /// One of every request the Matter panel makes.
    static var matterSamples: [IntegrationsServerRequest] {
        let device = "dev1", lock = "lock.front_door"
        let requests: [MatterServerRequest] = [
            .networkTopology(refresh: false), .networkTopology(refresh: true),
            .commission(code: "MT:Y.K9042C00KA0648G00", networkOnly: false),
            .commissionOnNetwork(pin: 20_202_021),
            .setWifiCredentials(networkName: "Home", password: "hunter2"),
            .setThread(dataset: "0e080000000000010000"),
            .nodeDiagnostics(deviceId: device), .pingNode(deviceId: device),
            .openCommissioningWindow(deviceId: device), .removeFabric(deviceId: device, fabricIndex: 2),
            .interviewNode(deviceId: device),
            .lockInfo(entityId: lock), .lockUsers(entityId: lock),
            .setLockUser(entityId: lock, MatterLockUserParameters(userIndex: 1, userName: "Ana")),
            .setLockUser(entityId: lock, MatterLockUserParameters()),
            .clearLockUser(entityId: lock, userIndex: 1),
            .setLockCredential(
                entityId: lock,
                MatterLockCredentialParameters(credentialType: .pin, credentialData: "1234", userIndex: 1)
            ),
        ]
        return requests.map(IntegrationsServerRequest.matter)
    }

    /// One of every request the Thread panel makes, a router without a border agent id among them.
    static var threadSamples: [IntegrationsServerRequest] {
        let dataset = "01jdataset", address = "aabbccddeeff0011"
        let requests: [ThreadServerRequest] = [
            .listDatasets, .datasetTLV(datasetId: dataset),
            .addDatasetTLV(source: "manual", tlv: "0e080000000000010000"),
            .deleteDataset(datasetId: dataset), .setPreferredDataset(datasetId: dataset),
            .setPreferredBorderAgent(datasetId: dataset, borderAgentId: "agent1", extendedAddress: address),
            .setPreferredBorderAgent(datasetId: dataset, borderAgentId: nil, extendedAddress: address),
            .otbrInfo, .otbrCreateNetwork(extendedAddress: address),
            .otbrSetNetwork(extendedAddress: address, datasetId: dataset),
            .otbrSetChannel(extendedAddress: address, channel: 15),
        ]
        return requests.map(IntegrationsServerRequest.thread)
    }

    /// One of every request the other panels make: what several read, Bluetooth, MQTT, radio
    /// frequency, LoRaWAN, Modbus and Serial.
    static var otherSamples: [IntegrationsServerRequest] {
        [
            .common(.configEntries(domain: "zha")),
            .common(.updateDevice(deviceId: "dev1", nameByUser: "Plug", areaId: "kitchen")),
            .common(.updateDevice(deviceId: "dev1", nameByUser: "Plug", areaId: nil)),
            .bluetooth(.devices), .bluetooth(.configEntries(domain: "bluetooth")),
            .bluetooth(.configEntries(domain: nil)), .bluetooth(.enableConfigEntry(entryId: "01jentry")),
            .mqtt(.publish(topic: "home/lamp/set", payload: "{\"state\":\"ON\"}", qos: 1, retain: false)),
            .mqtt(.deviceDebugInfo(deviceId: "dev1")), .mqtt(.explorerStructure),
            .mqtt(.explorerDetails(.entity("light.lamp"))), .mqtt(.explorerDetails(.device("dev1"))),
            .mqtt(.explorerDetails(.artifact("a1"))),
            .radioFrequency(.list),
            .modbus(.connections), .modbus(.configEntries),
            .serial(.ports),
            .lorawan(.registryDevices), .lorawan(.configEntries),
        ]
    }

    /// One of every request the panels make over the WebSocket.
    static var webSocketSamples: [IntegrationsServerRequest] {
        zigbeeSamples + zwaveSamples + matterSamples + threadSamples + otherSamples
    }

    /// What the kit defines and nothing sends: a Z-Wave firmware uploaded over REST.
    static var notSentSamples: [IntegrationsServerRequest] {
        [
            .zwaveJS(.uploadFirmware(deviceId: "dev1", target: 0)),
            .zwaveJS(.uploadFirmware(deviceId: "dev1", target: nil)),
        ]
    }

    /// The command a request is sent as and its fields as the server is sent them, a `null` as
    /// `NSNull`: an action as `call_service`. `nil` for a request over REST.
    var sent: (name: String, fields: NSDictionary)? {
        guard let (name, data) = DashboardServerClient.integrationsCommand(of: message),
              let fields = (data.jsonText ?? "").data(using: .utf8)
              .flatMap({ try? JSONSerialization.jsonObject(with: $0) as? NSDictionary }) else {
            return nil
        }
        return (name, fields)
    }
}

extension IntegrationsServerSubscription {
    /// One of every subscription the panels open.
    static var samples: [IntegrationsServerSubscription] {
        let entry = "01jentry", device = "dev1"
        return [
            .zha(.permitJoin(duration: ZHAServerSubscription.permitDuration, ieee: nil)),
            .zha(.permitJoin(duration: 60, ieee: "00:0d:6f:00:0a:90:69:e7")),
            .zha(.reconfigure(ieee: "00:0d:6f:00:0a:90:69:e7")),
            .zwaveJS(.addNode(entryId: entry)),
            .zwaveJS(.addNode(entryId: entry, inclusionStrategy: .default, dsk: "12345-67890")),
            .zwaveJS(.removeNode(entryId: entry)), .zwaveJS(.removeFailedNode(deviceId: device)),
            .zwaveJS(.newDevices(entryId: entry)), .zwaveJS(.nodeStatus(deviceId: device)),
            .zwaveJS(.configParameterUpdates(deviceId: device)), .zwaveJS(.refreshNodeInfo(deviceId: device)),
            .zwaveJS(.rebuildRoutesProgress(entryId: entry)), .zwaveJS(.controllerStatistics(entryId: entry)),
            .zwaveJS(.nodeStatistics(deviceId: device)), .zwaveJS(.s2Inclusion(entryId: entry)),
            .zwaveJS(.firmwareUpdateStatus(deviceId: device)), .zwaveJS(.backupNVM(entryId: entry)),
            .zwaveJS(.restoreNVM(entryId: entry, data: "AAEC")), .zwaveJS(.logUpdates(entryId: entry)),
            .matter(.networkTopology), .thread(.discoverRouters),
            .bluetooth(.advertisements), .bluetooth(.scannerDetails),
            .bluetooth(.connectionAllocations(configEntryId: entry)),
            .bluetooth(.connectionAllocations(configEntryId: nil)),
            .bluetooth(.scannerState(configEntryId: entry)), .bluetooth(.scannerState(configEntryId: nil)),
            .mqtt(.topic("home/#", qos: 1)), .mqtt(.topic("home/#", qos: nil)),
            .lorawan(.devices),
        ]
    }

    /// The subscription's WebSocket name.
    var name: String {
        message.commandType ?? ""
    }
}
