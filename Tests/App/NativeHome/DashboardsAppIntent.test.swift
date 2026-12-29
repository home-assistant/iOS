import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The dashboards' pages' App Intent sends only those pages' commands, each with its own fields
/// and no other, and of what the frontend keeps only what the pages keep.
struct DashboardsAppIntentTests {
    @Test func everyRequestOfThePagesIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in DashboardsServerRequest.samples {
            let name = request.command
            let command = try #require(DashboardServerCommand(rawValue: name), "\(name) is not in the vocabulary")
            let fields = try #require(request.sentFields, "\(request)")
            #expect(DashboardsAppIntent.allows(command, fields: fields), "\(name) is refused")
            // A change is sent once: what the kit calls one, the vocabulary does too.
            #expect(command.changesServer == request.changesServer, "\(name)")
            commands.insert(command)
        }
        // And nothing is allowed that no page sends.
        #expect(commands == DashboardsAppIntent.commands)
        #expect(DashboardsAppIntent.commands.count == 26)
    }

    @Test func whatNoPageSendsYetIsRefused() throws {
        for request in DashboardsServerRequest.unsentSamples {
            // One of them is not even a command the app knows.
            guard let command = DashboardServerCommand(rawValue: request.command) else {
                continue
            }
            let fields = try #require(request.sentFields)
            #expect(!DashboardsAppIntent.allows(command, fields: fields), "\(request.command)")
        }
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .fireEvent, .executeScript, .createLongLivedAccessToken,
        .deleteRefreshToken, .deposeMFA, .createUser, .deleteUser, .updateCoreConfiguration, .callService,
        .updateEntityRegistryEntry, .removeDevice, .deleteArea, .restoreBackup, .supervisorAPI,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!DashboardsAppIntent.allows(command, fields: [:]))
        #expect(!DashboardsRequestField.allows(command, fields: [:]))
        #expect(DashboardsRequestField.fields(of: command) == nil)
    }

    @Test func aDashboardIsOnlyMadeToBeKeptByTheServerWithItsOwnFields() {
        let allows = { DashboardsAppIntent.allows(.createLovelaceDashboard, fields: $0) }
        #expect(allows(["url_path": "a-b", "mode": "storage", "title": "A", "require_admin": false]))
        #expect(allows(["url_path": "a-b", "mode": "storage", "title": "A", "icon": NSNull(), "show_in_sidebar": true]))
        #expect(!allows(["url_path": "a-b", "mode": "yaml", "title": "A"]))
        #expect(!allows(["url_path": "a-b", "title": "A"]))
        #expect(!allows(["url_path": "a-b", "mode": "storage", "title": "A", "filename": "/config/secrets.yaml"]))
        #expect(!allows(["mode": "storage", "title": "A"]))
    }

    @Test func aDashboardIsChangedAndDeletedByItsIdAlone() {
        #expect(DashboardsAppIntent.allows(.updateLovelaceDashboard, fields: ["dashboard_id": "a", "title": "B"]))
        #expect(!DashboardsAppIntent.allows(.updateLovelaceDashboard, fields: ["title": "B"]))
        #expect(!DashboardsAppIntent.allows(.updateLovelaceDashboard, fields: ["dashboard_id": "a", "mode": "yaml"]))
        #expect(DashboardsAppIntent.allows(.deleteLovelaceDashboard, fields: ["dashboard_id": "a"]))
        #expect(!DashboardsAppIntent.allows(.deleteLovelaceDashboard, fields: [:]))
        #expect(!DashboardsAppIntent.allows(.deleteLovelaceDashboard, fields: ["dashboard_id": "a", "force": true]))
        #expect(DashboardsAppIntent.allows(.updatePanel, fields: ["url_path": "energy", "title": NSNull()]))
        #expect(!DashboardsAppIntent.allows(.updatePanel, fields: ["title": "Power"]))
        #expect(!DashboardsAppIntent.allows(.updatePanel, fields: ["url_path": "energy", "config": [:]]))
    }

    @Test func aStoredConfigurationIsAWholeDashboardForOneAddress() {
        let allows = { DashboardsAppIntent.allows(.saveDashboardConfiguration, fields: $0) }
        #expect(allows(["url_path": "a-b", "config": ["views": []]]))
        #expect(allows(["url_path": NSNull(), "config": ["views": []]]))
        #expect(!allows(["url_path": "a-b"]))
        #expect(!allows(["url_path": "a-b", "config": NSNull()]))
        #expect(!allows(["url_path": "a-b", "config": "views: []"]))
        #expect(!allows(["url_path": "a-b", "config": ["views": []], "force": true]))
        // Its body is in no log.
        #expect(DashboardsAppIntent.unloggedCommands == [.saveDashboardConfiguration, .setupMFA])
        #expect(DashboardsAppIntent.unloggedCommands.isSubset(of: DashboardServerCommand.unloggedCommands))
    }

    @Test func aStoredConfigurationIsDeletedByItsAddressAlone() {
        let allows = { DashboardsAppIntent.allows(.deleteDashboardConfiguration, fields: $0) }
        #expect(allows(["url_path": "a-b"]))
        #expect(allows(["url_path": NSNull()]))
        #expect(!allows([:]))
        #expect(!allows(["url_path": "a-b", "force": true]))
    }

    @Test func onlyWhatThePagesKeepIsReadAndSaved() {
        #expect(DashboardsFrontendDataKey.allCases.map(\.rawValue) == ["core", "sidebar", "energy"])
        #expect(DashboardsFrontendDataKey.everyone == [.core, .energy])
        #expect(DashboardsFrontendDataKey.user == [.core, .sidebar, .energy])
        // The kit's keys are the app's.
        #expect(
            Set(DashboardsSystemDataKey.allCases.map(\.rawValue))
                == Set(DashboardsFrontendDataKey.everyone.map(\.rawValue))
        )
        #expect(
            Set(DashboardsUserDataKey.allCases.map(\.rawValue))
                == Set(DashboardsFrontendDataKey.user.map(\.rawValue))
        )

        #expect(DashboardsAppIntent.allows(.frontendSystemData, fields: ["key": "core"]))
        #expect(!DashboardsAppIntent.allows(.frontendSystemData, fields: ["key": "sidebar"]))
        #expect(!DashboardsAppIntent.allows(.frontendSystemData, fields: [:]))
        #expect(DashboardsAppIntent.allows(.setFrontendSystemData, fields: ["key": "core", "value": [:]]))
        #expect(!DashboardsAppIntent.allows(.setFrontendSystemData, fields: ["key": "home", "value": [:]]))
        #expect(!DashboardsAppIntent.allows(.setFrontendSystemData, fields: ["key": "core"]))
        #expect(DashboardsAppIntent.allows(.frontendUserData, fields: ["key": "sidebar"]))
        #expect(!DashboardsAppIntent.allows(.frontendUserData, fields: ["key": "language"]))
        #expect(DashboardsAppIntent.allows(.setFrontendUserData, fields: ["key": "sidebar", "value": [:]]))
        #expect(!DashboardsAppIntent.allows(.setFrontendUserData, fields: ["key": "theme", "value": [:]]))
        #expect(!DashboardsAppIntent.allows(.setFrontendUserData, fields: ["key": 1, "value": [:]]))
    }

    @Test func aResourceIsMadeChangedAndDeletedWithItsOwnFields() {
        #expect(DashboardsAppIntent.allows(.createLovelaceResource, fields: ["res_type": "module", "url": "/a.js"]))
        #expect(!DashboardsAppIntent.allows(.createLovelaceResource, fields: ["url": "/a.js"]))
        #expect(DashboardsAppIntent.allows(
            .updateLovelaceResource,
            fields: ["resource_id": "a", "res_type": "css", "url": "/a.css"]
        ))
        #expect(!DashboardsAppIntent.allows(.updateLovelaceResource, fields: ["res_type": "css", "url": "/a.css"]))
        #expect(DashboardsAppIntent.allows(.deleteLovelaceResource, fields: ["resource_id": "a"]))
        #expect(!DashboardsAppIntent.allows(.deleteLovelaceResource, fields: ["resource_id": "a", "url": "/a"]))
    }

    @Test func aSetUpIsStartedForAModuleOrOneOfItsStepsIsAnswered() {
        let allows = { DashboardsAppIntent.allows(.setupMFA, fields: $0) }
        #expect(allows(["mfa_module_id": "totp"]))
        #expect(allows(["flow_id": "f", "user_input": ["code": "123456"]]))
        #expect(!allows(["flow_id": "f"]))
        #expect(!allows(["mfa_module_id": "totp", "flow_id": "f", "user_input": [:]]))
        #expect(!allows([:]))
        #expect(!allows(["mfa_module_id": "totp", "user_id": "someone"]))
    }

    @Test func onlyTheEnergyConfigurationsOwnListsAreSaved() {
        let allows = { DashboardsAppIntent.allows(.saveEnergyPreferences, fields: $0) }
        #expect(allows(["energy_sources": [], "device_consumption": [], "device_consumption_water": []]))
        #expect(allows(["device_consumption_gas": [], "device_consumption_heat": [], "fixed_costs": []]))
        #expect(!allows(["energy_sources": [], "url_path": "a"]))
        #expect(!allows(["anything": []]))
        #expect(DashboardsAppIntent.allows(.statisticIds, fields: ["statistic_type": NSNull()]))
        #expect(!DashboardsAppIntent.allows(.statisticIds, fields: ["statistic_ids": ["a"]]))
        #expect(DashboardsAppIntent.allows(.statisticsMetadata, fields: ["statistic_ids": ["sensor.energy"]]))
        #expect(!DashboardsAppIntent.allows(.statisticsMetadata, fields: [:]))
        #expect(!DashboardsAppIntent.allows(.statisticsMetadata, fields: ["statistic_ids": NSNull()]))
        #expect(!DashboardsAppIntent.allows(.statisticsMetadata, fields: ["statistic_ids": ["a"], "url_path": "b"]))
        #expect(DashboardsAppIntent.allows(.configEntries, fields: ["type_filter": ["service"], "domain": "a"]))
        #expect(!DashboardsAppIntent.allows(.configEntries, fields: ["entry_id": "a"]))
        #expect(DashboardsAppIntent.allows(.dashboardConfiguration, fields: ["url_path": NSNull(), "force": false]))
        #expect(!DashboardsAppIntent.allows(.dashboardConfiguration, fields: ["url_path": "a", "config": [:]]))
        #expect(!DashboardsAppIntent.allows(.validateEnergy, fields: ["anything": true]))
    }

    @Test func theFieldsAreNamedAsTheServerReadsThem() {
        #expect(DashboardsRequestField.allCases.map(\.rawValue) == [
            "url_path", "mode", "title", "icon", "require_admin", "show_in_sidebar", "dashboard_id", "force",
            "config", "key", "value", "res_type", "url", "resource_id", "mfa_module_id", "flow_id", "user_input",
            "energy_sources", "device_consumption", "device_consumption_water", "device_consumption_gas",
            "device_consumption_heat", "fixed_costs", "statistic_type", "statistic_ids", "type_filter", "domain",
        ])
        #expect(DashboardsRequestField.storageMode == "storage")
        // Every command of the intent has its fields said, and no other command has.
        for command in DashboardServerCommand.allCases {
            let isSaid = DashboardsRequestField.fields(of: command) != nil
            #expect(isSaid == DashboardsAppIntent.commands.contains(command), "\(command.rawValue)")
        }
    }

    @Test func theIntentIsHiddenAndRefusesWhatIsNotItsOwn() async {
        #expect(!DashboardsAppIntent.isDiscoverable)
        let foreign = DashboardsAppIntent(serverId: "none", command: .deleteUser, dataJSON: #"{"user_id":"a"}"#)
        await #expect(throws: ShortcutAppIntentError.self) {
            _ = try await foreign.perform()
        }
        // The system makes the intent empty and sets what it is given.
        let unknown = DashboardsAppIntent()
        unknown.serverId = "none"
        unknown.command = "not/a_command"
        unknown.dataJSON = "{}"
        await #expect(throws: ShortcutAppIntentError.self) {
            _ = try await unknown.perform()
        }
        let malformed = DashboardsAppIntent(serverId: "none", command: .lovelaceInfo, dataJSON: "[]")
        await #expect(throws: (any Error).self) {
            _ = try await malformed.perform()
        }
    }
}
