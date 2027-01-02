import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The integrations' panels' App Intent sends only the panels' commands and actions, a script
/// only when it publishes one packet, an entry's disabling only when it enables it, and knows
/// what holds a key, a code or a password.
struct IntegrationsAppIntentTests {
    private static func command(of request: IntegrationsServerRequest) throws
        -> (DashboardServerCommand, [String: Any]) {
        let sent = try #require(request.sent)
        let command = try #require(DashboardServerCommand(rawValue: sent.name), "\(sent.name) is not in the vocabulary")
        let fields = try #require(sent.fields as? [String: Any])
        return (command, fields)
    }

    @Test func everyRequestOfThePanelsIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in IntegrationsServerRequest.webSocketSamples {
            let (command, fields) = try Self.command(of: request)
            #expect(IntegrationsAppIntent.allows(command, fields: fields), "\(command.rawValue) is refused")
            // A change is sent once. An action is never sent twice, even one that only reads.
            if command == .callService {
                #expect(command.changesServer)
            } else {
                #expect(command.changesServer == request.changesServer, "\(command.rawValue)")
            }
            commands.insert(command)
        }
        // And nothing is allowed that no panel sends.
        #expect(commands == IntegrationsAppIntent.commands)
        #expect(IntegrationsAppIntent.commands.count == 95)
    }

    @Test(arguments: [
        (IntegrationsServerRequest.zigbeeSamples, IntegrationsAppIntent.zigbeeCommands, 27),
        (IntegrationsServerRequest.zwaveSamples, IntegrationsAppIntent.zwaveCommands, 37),
        (IntegrationsServerRequest.matterSamples, IntegrationsAppIntent.matterCommands, 11),
        (IntegrationsServerRequest.threadSamples, IntegrationsAppIntent.threadCommands, 10),
        (
            IntegrationsServerRequest.otherSamples,
            IntegrationsAppIntent.commonCommands.union(IntegrationsAppIntent.mqttCommands)
                .union(IntegrationsAppIntent.radioFrequencyCommands).union(IntegrationsAppIntent.modbusCommands)
                .union(IntegrationsAppIntent.serialCommands),
            11
        ),
    ])
    func aProtocolsAllowlistIsWhatItsPanelSends(
        samples: [IntegrationsServerRequest],
        allowed: Set<DashboardServerCommand>,
        count: Int
    ) throws {
        let sent = try Set(samples.map { try Self.command(of: $0).0 })
        #expect(sent == allowed)
        #expect(allowed.count == count)
    }

    @Test(arguments: [
        DashboardServerCommand.threadDatasetTLV, .threadAddDatasetTLV, .matterSetThread, .matterSetWifiCredentials,
        .matterCommission, .matterCommissionOnNetwork, .zwaveGrantSecurityClasses, .zwaveTryParseDSK,
        .zwaveValidateDSKAndEnterPIN, .zwaveParseQRCode, .zwaveProvisionSmartStartNode,
        .zwaveUnprovisionSmartStartNode, .zwaveInvokeCCApi, .zhaRestoreNetworkBackup, .callService, .executeScript,
    ])
    func whatHoldsAKeyACodeOrAPasswordIsInNoLog(command: DashboardServerCommand) {
        #expect(IntegrationsAppIntent.unloggedCommands.contains(command))
        #expect(IntegrationsAppIntent.commands.contains(command))
        let error = HAError.external(.init(code: "invalid_format", message: "dataset 0e08000000 is not valid"))
        let log = DashboardServerClient.integrationsFailureLog(command, error: error)
        #expect(log == "Dashboard: \(command.rawValue) failed: invalid_format")
    }

    @Test func whatHoldsNoSecretIsLoggedWithWhatTheServerSaid() {
        #expect(IntegrationsAppIntent.unloggedCommands.count == 16)
        // Every page performs actions and runs scripts: the WebSocket logs those without their codes.
        let actions: Set<DashboardServerCommand> = [.callService, .executeScript]
        #expect(
            IntegrationsAppIntent.unloggedCommands.subtracting(actions)
                .isSubset(of: DashboardServerCommand.unloggedCommands)
        )
        let error = HAError.external(.init(code: "not_found", message: "No such group"))
        let log = DashboardServerClient.integrationsFailureLog(.zhaGroup, error: error)
        #expect(log.hasPrefix("Dashboard: zha/group failed: "))
        #expect(log.contains("No such group"))
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .fireEvent, .generateBackup, .setFrontendUserData,
        .createLongLivedAccessToken, .deleteRefreshToken, .supervisorAPI, .updateCoreConfiguration, .createUser,
        .deleteArea, .removeDevice, .signPath, .updateEntityRegistryEntry, .updateConfigEntry, .restoreBackup,
        .deleteBackup, .saveDashboardConfiguration, .createAssistPipeline, .deleteSubentry, .states,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!IntegrationsAppIntent.allows(command, fields: [:]))
    }

    // MARK: - What only some fields may be sent with

    @Test func ofAnIntegrationsEntriesOnlyTheDomainIsAsked() {
        #expect(IntegrationsAppIntent.allows(.configEntries, fields: [:]))
        #expect(IntegrationsAppIntent.allows(.configEntries, fields: ["domain": "zha"]))
        #expect(!IntegrationsAppIntent.allows(.configEntries, fields: ["domain": "zha", "type_filter": ["hub"]]))
        #expect(IntegrationsAppIntent.allows(.deviceRegistry, fields: [:]))
        #expect(!IntegrationsAppIntent.allows(.deviceRegistry, fields: ["anything": true]))
    }

    @Test func aDeviceIsOnlyNamedAndPlaced() {
        #expect(IntegrationsAppIntent.allows(.updateDevice, fields: ["device_id": "d", "name_by_user": "Plug"]))
        #expect(IntegrationsAppIntent.allows(
            .updateDevice,
            fields: ["device_id": "d", "name_by_user": "Plug", "area_id": "kitchen"]
        ))
        #expect(!IntegrationsAppIntent.allows(.updateDevice, fields: ["name_by_user": "Plug"]))
        #expect(!IntegrationsAppIntent.allows(.updateDevice, fields: ["device_id": "d", "disabled_by": "user"]))
        #expect(!IntegrationsAppIntent.allows(.updateDevice, fields: ["device_id": "d", "labels": ["a"]]))
        #expect(IntegrationsAppIntent.deviceFields == ["device_id", "name_by_user", "area_id"])
    }

    @Test func anEntryIsOnlyEnabled() {
        #expect(IntegrationsAppIntent.allows(
            .disableConfigEntry,
            fields: ["entry_id": "e", "disabled_by": NSNull()]
        ))
        #expect(!IntegrationsAppIntent.allows(.disableConfigEntry, fields: ["entry_id": "e", "disabled_by": "user"]))
        #expect(!IntegrationsAppIntent.allows(.disableConfigEntry, fields: ["entry_id": "e"]))
        #expect(!IntegrationsAppIntent.allows(
            .disableConfigEntry,
            fields: ["entry_id": "e", "disabled_by": NSNull(), "more": 1]
        ))
    }

    @Test func aScriptOnlyPublishesOnePacket() {
        let packet: [String: Any] = ["topic": "a/b", "payload": "1", "qos": 0, "retain": false]
        let step: [String: Any] = ["action": "mqtt.publish", "data": packet]
        #expect(IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": [step]]))
        #expect(IntegrationsAppIntent.publishes(["sequence": [step]]))
        #expect(IntegrationsAppIntent.publishAction == "mqtt.publish")
        #expect(IntegrationsAppIntent.publishFields == ["topic", "payload", "qos", "retain"])

        // Nothing else is run from here: another action, a second step, a variable, a packet with more.
        let restart: [String: Any] = ["action": "homeassistant.restart", "data": packet]
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": [restart]]))
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": [step, step]]))
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": [[String: Any]]()]))
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": [step], "variables": ["a": 1]]))
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": "mqtt.publish"]))
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: [:]))
        var targeted = step
        targeted["target"] = ["entity_id": "light.a"]
        #expect(!IntegrationsAppIntent.allows(.executeScript, fields: ["sequence": [targeted]]))
        var longer = packet
        longer["evaluate_payload"] = true
        #expect(!IntegrationsAppIntent.allows(
            .executeScript,
            fields: ["sequence": [["action": "mqtt.publish", "data": longer]]]
        ))
        #expect(!IntegrationsAppIntent.allows(
            .executeScript,
            fields: ["sequence": [["action": "mqtt.publish", "data": "a/b"]]]
        ))
    }

    @Test func onlyThePanelsActionsArePerformed() {
        func action(_ domain: String, _ service: String, target: [String: Any]? = nil) -> [String: Any] {
            var fields: [String: Any] = [
                "domain": domain, "service": service, "service_data": [String: Any](), "return_response": false,
            ]
            fields["target"] = target
            return fields
        }
        let lock = ["entity_id": "lock.front_door"]
        #expect(IntegrationsAppIntent.allows(.callService, fields: action("zha", "remove")))
        #expect(IntegrationsAppIntent.allows(.callService, fields: action("zha", "issue_zigbee_cluster_command")))
        #expect(IntegrationsAppIntent.allows(.callService, fields: action("matter", "get_lock_users", target: lock)))
        #expect(IntegrationsAppIntent.service(in: action("zha", "remove")) == .zhaRemoveDevice)

        // Another domain's action, a lock's without its lock, a Zigbee one aimed at something, one
        // aimed at an area, one with a field more or one less.
        #expect(!IntegrationsAppIntent.allows(.callService, fields: action("homeassistant", "restart")))
        #expect(!IntegrationsAppIntent.allows(.callService, fields: action("zha", "permit")))
        #expect(!IntegrationsAppIntent.allows(.callService, fields: action("lock", "unlock", target: lock)))
        #expect(!IntegrationsAppIntent.allows(.callService, fields: action("matter", "get_lock_users")))
        #expect(!IntegrationsAppIntent.allows(.callService, fields: action("zha", "remove", target: lock)))
        #expect(!IntegrationsAppIntent.allows(
            .callService,
            fields: action("matter", "set_lock_user", target: ["area_id": "hall"])
        ))
        #expect(!IntegrationsAppIntent.allows(
            .callService,
            fields: action("matter", "set_lock_user", target: ["entity_id": "lock.a", "area_id": "hall"])
        ))
        var more = action("zha", "remove")
        more["context"] = ["user_id": "someone"]
        #expect(!IntegrationsAppIntent.allows(.callService, fields: more))
        var fewer = action("zha", "remove")
        fewer["return_response"] = nil
        #expect(!IntegrationsAppIntent.allows(.callService, fields: fewer))
        var untyped = action("zha", "remove")
        untyped["service_data"] = "ieee"
        #expect(!IntegrationsAppIntent.allows(.callService, fields: untyped))
        #expect(!IntegrationsAppIntent.allows(.callService, fields: [:]))
        #expect(IntegrationsAppIntent.serviceFields == ["domain", "service", "service_data", "return_response"])
    }

    @Test func thePanelsActionsAreNamedAsTheServerNamesThem() {
        #expect(IntegrationsService.allCases.map(\.rawValue) == [
            "zha.set_zigbee_cluster_attribute", "zha.issue_zigbee_cluster_command", "zha.remove",
            "matter.get_lock_info", "matter.get_lock_users", "matter.set_lock_user", "matter.clear_lock_user",
            "matter.set_lock_credential",
        ])
        #expect(IntegrationsService(domain: "zha", service: "remove") == .zhaRemoveDevice)
        #expect(IntegrationsService(domain: "zha", service: "permit") == nil)
        #expect(IntegrationsService(domain: "light", service: "turn_on") == nil)
        #expect(IntegrationsService.allCases.filter(\.takesTarget) == [
            .matterLockInfo, .matterLockUsers, .matterSetLockUser, .matterClearLockUser, .matterSetLockCredential,
        ])
    }

    @Test func theIntentIsHiddenAndKeepsItsParameters() {
        #expect(!IntegrationsAppIntent.isDiscoverable)
        let intent = IntegrationsAppIntent(serverId: "s1", command: .zhaDevices, dataJSON: "{}")
        #expect(intent.serverId == "s1")
        #expect(intent.command == "zha/devices")
        #expect(intent.dataJSON == "{}")
    }
}
