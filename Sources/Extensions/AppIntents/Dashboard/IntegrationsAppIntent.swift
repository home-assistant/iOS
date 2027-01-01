import AppIntents
import Foundation
import Shared

/// Reads what the connectivity list and the integrations' panels show (Zigbee, Z-Wave, Matter,
/// Thread, Bluetooth, MQTT, LoRaWAN, radio frequency, Modbus, Serial), or asks the server to do what they offer.
/// Hands back the server's reply as JSON.
///
/// What cannot be taken back (a controller reset, a device removed, a network moved to another
/// channel, a Thread network's credentials replaced) is sent from here as anything else is: the
/// pages ask first, and the app sends nothing of theirs for anybody but an administrator. What it
/// is sent is never logged from here: a Thread dataset, a Z-Wave device's key, a Matter set-up code
/// and a Wi-Fi password are among it.
struct IntegrationsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Integrations"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the panels', by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON. A `null` among them is sent as `null`.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// What several panels read that is no protocol's own, and what the Bluetooth, LoRaWAN and Modbus
    /// panels read of the registries: an integration's entries, the devices, a device named once it was
    /// added, an adapter's entry enabled again.
    static let commonCommands: Set<DashboardServerCommand> = [
        .configEntries, .deviceRegistry, .updateDevice, .disableConfigEntry,
    ]

    /// The Zigbee panel's commands. Its three actions go as ``DashboardServerCommand/callService``.
    static let zigbeeCommands: Set<DashboardServerCommand> = [
        .zhaDevices, .zhaDevice, .zhaBindableDevices, .zhaGroupableDevices, .zhaBindDevices, .zhaUnbindDevices,
        .zhaBindGroup, .zhaUnbindGroup, .zhaClusters, .zhaClusterAttributes, .zhaClusterCommands, .zhaReadAttribute,
        .zhaGroups, .zhaGroup, .zhaAddGroup, .zhaRemoveGroups, .zhaAddGroupMembers, .zhaRemoveGroupMembers,
        .zhaConfiguration, .zhaUpdateConfiguration, .zhaNetworkSettings, .zhaCreateNetworkBackup, .zhaNetworkBackups,
        .zhaRestoreNetworkBackup, .zhaChangeChannel, .zhaRefreshTopology, .callService,
    ]

    /// The Z-Wave panel's commands. A firmware is uploaded over REST, which nothing here sends.
    static let zwaveCommands: Set<DashboardServerCommand> = [
        .zwaveNetworkStatus, .zwaveNetworkNeighbors, .zwaveDataCollectionStatus,
        .zwaveUpdateDataCollectionPreference, .zwaveProvisioningEntries, .zwaveStopInclusion, .zwaveStopExclusion,
        .zwaveGrantSecurityClasses, .zwaveTryParseDSK, .zwaveValidateDSKAndEnterPIN, .zwaveSupportsFeature,
        .zwaveParseQRCode, .zwaveLookupDevice, .zwaveProvisionSmartStartNode, .zwaveUnprovisionSmartStartNode,
        .zwaveNodeStatus, .zwaveNodeCapabilities, .zwaveNodeMetadata, .zwaveNodeAlerts, .zwaveConfigParameters,
        .zwaveSetConfigParameter, .zwaveSetRawConfigParameter, .zwaveRawConfigParameter, .zwaveInvokeCCApi,
        .zwaveRefreshNodeValues, .zwaveRefreshNodeCCValues, .zwaveRebuildNodeRoutes, .zwaveBeginRebuildingRoutes,
        .zwaveStopRebuildingRoutes, .zwaveIsNodeFirmwareUpdateInProgress, .zwaveIsAnyOTAFirmwareUpdateInProgress,
        .zwaveNodeFirmwareUpdateCapabilities, .zwaveAbortFirmwareUpdate, .zwaveHardResetController,
        .zwaveLogConfig, .zwaveUpdateLogConfig, .zwaveCancelSecureBootstrapS2,
    ]

    /// The Matter panel's commands. A lock's users and credentials go as
    /// ``DashboardServerCommand/callService``.
    static let matterCommands: Set<DashboardServerCommand> = [
        .matterNetworkTopology, .matterCommission, .matterCommissionOnNetwork, .matterSetWifiCredentials,
        .matterSetThread, .matterNodeDiagnostics, .matterPingNode, .matterOpenCommissioningWindow,
        .matterRemoveFabric, .matterInterviewNode, .callService,
    ]

    /// The Thread panel's commands, the OpenThread border router's among them.
    static let threadCommands: Set<DashboardServerCommand> = [
        .threadDatasets, .threadDatasetTLV, .threadAddDatasetTLV, .threadDeleteDataset,
        .threadSetPreferredDataset, .threadSetPreferredBorderAgent, .otbrInfo, .otbrCreateNetwork, .otbrSetNetwork,
        .otbrSetChannel,
    ]

    /// The MQTT panel's commands: a packet is published as a script of one action.
    static let mqttCommands: Set<DashboardServerCommand> = [
        .executeScript, .mqttDeviceDebugInfo, .mqttExplorerStructure, .mqttExplorerDetails,
    ]

    /// What the radio frequency, the Modbus and the Serial panels read.
    static let radioFrequencyCommands: Set<DashboardServerCommand> = [.radioFrequencyList]
    static let modbusCommands: Set<DashboardServerCommand> = [.modbusConnections]
    static let serialCommands: Set<DashboardServerCommand> = [.serialPorts]

    /// Only the integrations' panels' commands are sent from here.
    static let commands: Set<DashboardServerCommand> = commonCommands.union(zigbeeCommands).union(zwaveCommands)
        .union(matterCommands).union(threadCommands).union(mqttCommands).union(radioFrequencyCommands)
        .union(modbusCommands).union(serialCommands)

    /// The commands of whose fields nothing is in any log, nor of what the server says of them: a
    /// Thread network's credentials, a Z-Wave device's key or PIN and the codes it is added with, a
    /// Matter set-up code, a Wi-Fi password, a lock's credential (an action, or a command class's
    /// method), a packet (a script).
    static let unloggedCommands: Set<DashboardServerCommand> = [
        .threadDatasetTLV, .threadAddDatasetTLV, .matterSetThread, .matterSetWifiCredentials, .matterCommission,
        .matterCommissionOnNetwork, .zwaveGrantSecurityClasses, .zwaveTryParseDSK, .zwaveValidateDSKAndEnterPIN,
        .zwaveParseQRCode, .zwaveProvisionSmartStartNode, .zwaveUnprovisionSmartStartNode, .zwaveInvokeCCApi,
        .zhaRestoreNetworkBackup, .callService, .executeScript,
    ]

    /// What a device is named with once a panel added it: the device, its name and its area.
    static let deviceFields: Set<String> = ["device_id", "name_by_user", "area_id"]

    /// What an action is performed with, besides the entity it may be performed on.
    static let serviceFields: Set<String> = ["domain", "service", "service_data", "return_response"]

    /// What a packet is published with.
    static let publishFields: Set<String> = ["topic", "payload", "qos", "retain"]

    /// The action a packet is published by.
    static let publishAction = "mqtt.publish"

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard commands.contains(command) else {
            return false
        }
        switch command {
        case .configEntries:
            // An integration's entries, or every entry: nothing else is asked of them.
            return Set(fields.keys).isSubset(of: ["domain"])
        case .deviceRegistry:
            return fields.isEmpty
        case .updateDevice:
            return fields["device_id"] is String && Set(fields.keys).isSubset(of: deviceFields)
        case .disableConfigEntry:
            // An entry is only enabled again from a panel: disabling one is the integrations' page's.
            return Set(fields.keys) == ["entry_id", "disabled_by"] && fields["disabled_by"] is NSNull
        case .callService:
            return service(in: fields) != nil
        case .executeScript:
            return publishes(fields)
        default:
            return true
        }
    }

    /// The action a `call_service` performs, when it is one of the panels' and is written as they
    /// write it: a lock's with the lock as its target, a Zigbee device's with none.
    static func service(in fields: [String: Any]) -> IntegrationsService? {
        guard let domain = fields["domain"] as? String, let name = fields["service"] as? String,
              let service = IntegrationsService(domain: domain, service: name),
              fields["service_data"] is [String: Any], fields["return_response"] is Bool else {
            return nil
        }
        var written = serviceFields
        if service.takesTarget {
            guard let target = fields["target"] as? [String: Any], Set(target.keys) == ["entity_id"] else {
                return nil
            }
            written.insert("target")
        }
        return Set(fields.keys) == written ? service : nil
    }

    /// Whether a script is the one the MQTT panel runs: one action, which publishes one packet.
    static func publishes(_ fields: [String: Any]) -> Bool {
        guard Set(fields.keys) == ["sequence"], let sequence = fields["sequence"] as? [[String: Any]],
              sequence.count == 1, let step = sequence.first, Set(step.keys) == ["action", "data"],
              step["action"] as? String == publishAction, let packet = step["data"] as? [String: Any] else {
            return false
        }
        return Set(packet.keys) == publishFields
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let command = DashboardServerCommand(rawValue: command),
              let data = dataJSON.data(using: .utf8),
              let fields = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              Self.allows(command, fields: fields) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(to: command, on: server(), data: fields))
    }
}
