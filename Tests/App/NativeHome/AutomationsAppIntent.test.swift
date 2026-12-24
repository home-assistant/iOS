import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The automations' App Intent sends only the editors', the traces' and the blueprints' commands,
/// performs only an automation's, a script's and a scene's actions, and runs actions with nothing
/// beside them.
struct AutomationsAppIntentTests {
    private static func fields(of request: AutomationsServerRequest) -> [String: Any]? {
        (request.body?.jsonText ?? "{}").data(using: .utf8)
            .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    }

    @Test func everyRequestOfThePagesIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in AutomationsServerRequest.webSocketSamples {
            let name = try #require(request.command)
            let command = try #require(DashboardServerCommand(rawValue: name), "\(name) is not in the vocabulary")
            let fields = try #require(Self.fields(of: request))
            #expect(AutomationsAppIntent.allows(command, fields: fields), "\(name) is refused")
            // A change is sent once: what the kit calls one, the vocabulary does too.
            #expect(command.changesServer == request.changesServer, "\(name)")
            commands.insert(command)
        }
        // And nothing is allowed that no page sends.
        #expect(commands == AutomationsAppIntent.commands)
        #expect(AutomationsAppIntent.commands.count == 20)
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .fireEvent, .generateBackup, .setFrontendUserData,
        .createLongLivedAccessToken, .deleteRefreshToken, .supervisorAPI, .updateCoreConfiguration, .createUser,
        .deleteArea, .removeDevice, .signPath, .updateEntityRegistryEntry,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!AutomationsAppIntent.allows(command, fields: [:]))
    }

    @Test(arguments: [
        ("automation", "trigger"), ("automation", "turn_on"), ("automation", "turn_off"), ("scene", "turn_on"),
        ("scene", "apply"), ("script", "good_night"), ("script", "a1_b2"),
    ])
    func anAutomationsAScriptsAndAScenesActionsArePerformed(domain: String, service: String) {
        let fields: [String: Any] = ["domain": domain, "service": service, "service_data": ["entity_id": "x.y"]]
        #expect(AutomationsAppIntent.allows(.callService, fields: fields))
    }

    @Test(arguments: [
        ("homeassistant", "restart"), ("homeassistant", "stop"), ("lock", "unlock"), ("automation", "reload"),
        ("scene", "create"), ("scene", "delete"), ("script", ""), ("script", "Good Night"), ("script", "a.b"),
        ("backup", "create"), ("", "trigger"),
    ])
    func noOtherActionIsPerformed(domain: String, service: String) {
        let fields: [String: Any] = ["domain": domain, "service": service, "service_data": [String: Any]()]
        #expect(!AutomationsAppIntent.allows(.callService, fields: fields))
    }

    @Test func anActionIsPerformedWithItsDomainNameAndDataAlone() {
        let data: [String: Any] = ["entity_id": "automation.morning"]
        #expect(!AutomationsAppIntent.allows(.callService, fields: [:]))
        #expect(!AutomationsAppIntent.allows(.callService, fields: ["domain": "automation", "service": "trigger"]))
        #expect(!AutomationsAppIntent.allows(
            .callService,
            fields: ["domain": "automation", "service": "trigger", "service_data": data, "target": data]
        ))
        #expect(!AutomationsAppIntent.allows(
            .callService,
            fields: ["domain": "automation", "service": "trigger", "service_data": "automation.morning"]
        ))
        #expect(!AutomationsAppIntent.allows(
            .callService,
            fields: ["domain": 1, "service": "trigger", "service_data": data]
        ))
    }

    @Test func actionsAreRunWithNothingBesideThem() {
        #expect(AutomationsAppIntent.allows(.executeScript, fields: ["sequence": [[String: Any]]()]))
        #expect(!AutomationsAppIntent.allows(.executeScript, fields: [:]))
        #expect(!AutomationsAppIntent.allows(.executeScript, fields: ["sequence": [Any](), "variables": [:]]))
    }

    @Test func theActionsTheEditorsPerformAreNamedAsTheServerNamesThem() {
        #expect(AutomationsService.allCases.map(\.rawValue) == [
            "automation.trigger", "automation.turn_on", "automation.turn_off", "scene.turn_on", "scene.apply",
        ])
        #expect(AutomationsService.scriptDomain == "script")
        #expect(AutomationsAppIntent.serviceFields == ["domain", "service", "service_data"])
        #expect(AutomationsAppIntent.scriptFields == ["sequence"])
    }
}
