import AppIntents
import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The hidden App Intents the dashboards run: each sends its own command with its fields, refuses
/// commands that are not its own, and fails for a server the app does not have.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerAppIntentsTests {
    @available(iOS 17.0, *)
    @Test func noDashboardIntentIsOfferedInShortcuts() {
        let intents: [any DashboardServerAppIntent] = [
            BrowseMediaAppIntent(), ChangeCalendarEventAppIntent(), ConfigPanelAppIntent(),
            GetAreaRegistryAppIntent(), GetAutomaticEntityIdsAppIntent(), GetCommonControlsAppIntent(),
            GetConvertibleUnitsAppIntent(), GetCurrentUserAppIntent(), GetDashboardConfigurationAppIntent(),
            GetDashboardPictureAppIntent(), GetDeviceRegistryAppIntent(), GetEnergyInfoAppIntent(),
            GetEnergyPreferencesAppIntent(), GetEnergyStatisticsAppIntent(), GetEntityHistoryAppIntent(),
            GetEntityIconsAppIntent(), GetEntityOrderAppIntent(), GetEntityRegistryAppIntent(),
            GetEntityRegistryEntryAppIntent(), GetFloorRegistryAppIntent(), GetFrontendSystemDataAppIntent(),
            GetFrontendTranslationsAppIntent(), GetFrontendUserDataAppIntent(), GetHistoryPeriodAppIntent(),
            GetLogbookAppIntent(), GetLogbookPeriodAppIntent(), GetPanelsAppIntent(), GetRelatedItemsAppIntent(),
            GetRepairsAppIntent(), GetScriptConfigurationAppIntent(), GetServerConfigurationAppIntent(),
            GetStatisticsAppIntent(), GetStatisticsMetadataAppIntent(), GetThemesAppIntent(),
            IgnoreConfigFlowAppIntent(), IgnoreRepairsIssueAppIntent(), MoveTodoItemAppIntent(),
            PerformDashboardActionAppIntent(), ProfileAppIntent(), RecorderStatisticsAppIntent(),
            RegistriesAppIntent(), RegistriesRESTAppIntent(), RemoveEntityRegistryEntryAppIntent(),
            SystemAppIntent(), SystemPagesAppIntent(), SystemPagesRESTAppIntent(), ToggleDashboardEntityAppIntent(),
            UpdateEntityRegistryEntryAppIntent(),
            AutomationsAppIntent(), AutomationsRESTAppIntent(),
            VoiceAppIntent(), VoiceRESTAppIntent(),
            IntegrationsAppIntent(),
            AppsAppIntent(), AppsRESTAppIntent(),
        ]
        for intent in intents {
            #expect(!type(of: intent).isDiscoverable, "\(type(of: intent)) is offered in Shortcuts")
        }
    }

    // MARK: - Reads

    @Test func theServersRegistriesAndSettingsAreReadByTheirCommands() async throws {
        let stub = DashboardTestServer.install(respond: { request in
            .success(HAData(value: ["command": request.type.command]))
        })
        let id = stub.server.identifier.rawValue
        let replies = try await [
            GetAreaRegistryAppIntent(serverId: id).perform().value,
            GetCommonControlsAppIntent(serverId: id).perform().value,
            GetCurrentUserAppIntent(serverId: id).perform().value,
            GetDeviceRegistryAppIntent(serverId: id).perform().value,
            GetEnergyPreferencesAppIntent(serverId: id).perform().value,
            GetEntityRegistryAppIntent(serverId: id).perform().value,
            GetFloorRegistryAppIntent(serverId: id).perform().value,
            GetPanelsAppIntent(serverId: id).perform().value,
            GetRepairsAppIntent(serverId: id).perform().value,
            GetServerConfigurationAppIntent(serverId: id).perform().value,
            GetThemesAppIntent(serverId: id).perform().value,
        ]
        let commands: [DashboardServerCommand] = [
            .areaRegistry, .commonControls, .currentUser, .deviceRegistry, .energyPreferences, .entityRegistry,
            .floorRegistry, .panels, .repairs, .serverConfiguration, .themes,
        ]
        #expect(
            replies == commands
                .map { #"{"command":"\#($0.rawValue.replacingOccurrences(of: "/", with: "\\/"))"}"# }
        )
        #expect(stub.sentCommands == commands.map(\.rawValue))
    }

    @Test func theFrontendsDataIsReadByItsKey() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: ["value": 1])) })
        let id = stub.server.identifier.rawValue
        _ = try await GetFrontendSystemDataAppIntent(serverId: id, key: "core").perform()
        #expect(stub.sentData(.frontendSystemData)?["key"] as? String == "core")
        _ = try await GetFrontendUserDataAppIntent(serverId: id, key: "language").perform()
        #expect(stub.sentData(.frontendUserData)?["key"] as? String == "language")
        _ = try await GetEntityIconsAppIntent(serverId: id).perform()
        #expect(stub.sentData(.icons)?["category"] as? String == "entity")
    }

    @Test func translationsAreReadForTheIntegrationsAskedFor() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: ["resources": [:]])) })
        let id = stub.server.identifier.rawValue
        _ = try await GetFrontendTranslationsAppIntent(serverId: id, language: "nl", category: "title").perform()
        let all = try #require(stub.sentData(.translations))
        #expect(all["language"] as? String == "nl")
        #expect(all["category"] as? String == "title")
        #expect(all["integration"] == nil)
        _ = try await GetFrontendTranslationsAppIntent(
            serverId: id,
            language: "nl",
            category: "entity",
            integrations: ["hue"]
        ).perform()
        #expect(stub.sentData(.translations)?["integration"] as? [String] == ["hue"])
        _ = try await GetFrontendTranslationsAppIntent(
            serverId: id,
            language: "nl",
            category: "selector",
            integrations: []
        ).perform()
        #expect(stub.sentData(.translations)?["integration"] == nil)
    }

    /// What the automation and script editors and the traces call the actions and the
    /// integrations' own triggers and conditions.
    @Test(arguments: ["services", "triggers", "conditions"])
    func theAutomationEditorsTranslationsAreRead(category: String) async throws {
        let stub = DashboardTestServer.install(respond: { _ in
            .success(HAData(value: ["resources": ["component.light.\(category).turn_on.name": "Turn on"]]))
        })
        let reply = try await GetFrontendTranslationsAppIntent(
            serverId: stub.server.identifier.rawValue,
            language: "en",
            category: category,
            integrations: ["light"]
        ).perform().value
        let sent = try #require(stub.sentData(.translations))
        #expect(sent["category"] as? String == category)
        #expect(sent["language"] as? String == "en")
        #expect(sent["integration"] as? [String] == ["light"])
        #expect(reply?.contains("Turn on") == true)
    }

    @Test func translationsOfAnotherCategoryAreNotRead() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: ["resources": [:]])) })
        let intent = GetFrontendTranslationsAppIntent(
            serverId: stub.server.identifier.rawValue,
            language: "nl",
            category: "exceptions"
        )
        await #expect(throws: ShortcutAppIntentError.self) { try await intent.perform() }
        #expect(stub.sentData(.translations) == nil)
    }

    @Test func aDashboardsConfigurationIsReadByItsPath() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: ["views": []])) })
        let id = stub.server.identifier.rawValue
        let reply = try await GetDashboardConfigurationAppIntent(serverId: id, urlPath: "lovelace-home").perform().value
        #expect(reply == #"{"views":[]}"#)
        #expect(stub.sentData(.dashboardConfiguration)?["url_path"] as? String == "lovelace-home")
        #expect(stub.sentData(.dashboardConfiguration)?["force"] as? Bool == false)
        _ = try await GetDashboardConfigurationAppIntent(serverId: id, urlPath: nil).perform()
        #expect(stub.sentData(.dashboardConfiguration)?["url_path"] is NSNull)
    }

    @Test func theEntityOrderNeedsAListOfStates() async throws {
        let stub = DashboardTestServer.install(replies: ["get_states": ["entity_id": "light.a"]])
        await #expect(throws: ShortcutAppIntentError.self) {
            try await GetEntityOrderAppIntent(serverId: stub.server.identifier.rawValue).perform()
        }
    }

    @Test func theEntityOrderIsTheStatesOrder() async throws {
        let stub = DashboardTestServer.install(replies: ["get_states": [["entity_id": "b.b"], ["entity_id": "a.a"]]])
        let order = try await GetEntityOrderAppIntent(serverId: stub.server.identifier.rawValue).perform().value
        #expect(order == #"["b.b","a.a"]"#)
    }

    // MARK: - Refusals

    @Test func anIntentForAServerTheAppDoesNotHaveFails() async {
        _ = DashboardTestServer.install()
        await #expect(throws: ShortcutAppIntentError.self) {
            try await GetPanelsAppIntent(serverId: "gone").perform()
        }
    }

    @Test func anIntentForAServerWithoutAConnectionFails() async {
        let server = DashboardTestServer.installUnreachable()
        await #expect(throws: ShortcutAppIntentError.self) {
            try await GetPanelsAppIntent(serverId: server.identifier.rawValue).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await GetEntityOrderAppIntent(serverId: server.identifier.rawValue).perform()
        }
    }

    @Test func aPagesIntentOnlySendsItsOwnCommands() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let id = stub.server.identifier.rawValue
        // Each is handed another page's command, or fields that are not a JSON object.
        await #expect(throws: ShortcutAppIntentError.self) {
            try await BrowseMediaAppIntent(serverId: id, command: .changePassword, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await BrowseMediaAppIntent(serverId: id, command: .browseMediaSource, dataJSON: "[]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await ChangeCalendarEventAppIntent(serverId: id, command: .fireEvent, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await ConfigPanelAppIntent(serverId: id, command: .removeEntityRegistryEntry, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await ProfileAppIntent(serverId: id, command: .fireEvent, dataJSON: "{}").perform()
        }
        // One's own profile is changed by its name and picture alone.
        await #expect(throws: ShortcutAppIntentError.self) {
            try await ProfileAppIntent(
                serverId: id,
                command: .updateOwnProfile,
                dataJSON: #"{"name":"Alex","user_id":"other"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RecorderStatisticsAppIntent(serverId: id, command: .history, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemAppIntent(
                serverId: id,
                command: .supervisorAPI,
                dataJSON: #"{"endpoint":"/host/reboot","method":"post"}"#
            )
            .perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await UpdateEntityRegistryEntryAppIntent(serverId: id, entityId: "light.a", changes: "[1]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await UpdateEntityRegistryEntryAppIntent(
                serverId: id,
                entityId: "light.a",
                changes: #"{"name":"Desk","aliases":["Lamp"]}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RegistriesAppIntent(serverId: id, command: .changePassword, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RegistriesAppIntent(serverId: id, command: .createLabel, dataJSON: "[]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RegistriesAppIntent(
                serverId: id,
                command: .updateCoreConfiguration,
                dataJSON: #"{"location_name":"Cabin"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RegistriesAppIntent(serverId: id, command: .signPath, dataJSON: #"{"path":"/api/states"}"#)
                .perform()
        }
        // The registries' REST intent sends nothing to a path that is not one of its own, nor a
        // file to one that takes none.
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RegistriesRESTAppIntent(serverId: id, method: "POST", path: "services/homeassistant/restart")
                .perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await RegistriesRESTAppIntent(serverId: id, method: "POST", path: "image/upload").perform()
        }
        // The system's pages' intents send no other page's command, nothing to the Supervisor or
        // as an action that the pages do not, no path signed that is not a download of theirs,
        // and nothing over REST to a path that is not one of their own.
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesAppIntent(serverId: id, command: .changePassword, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesAppIntent(serverId: id, command: .backupInfo, dataJSON: "[]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesAppIntent(
                serverId: id,
                command: .supervisorAPI,
                dataJSON: #"{"endpoint":"/core/restart","method":"post"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesAppIntent(
                serverId: id,
                command: .callService,
                dataJSON: #"{"domain":"homeassistant","service":"stop"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesAppIntent(serverId: id, command: .signPath, dataJSON: #"{"path":"/api/states"}"#)
                .perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesRESTAppIntent(
                serverId: id,
                method: "POST",
                path: "/api/services/homeassistant/restart",
                bodyJSON: "{}"
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesRESTAppIntent(
                serverId: id,
                method: "POST",
                path: "/api/states/sensor.outside",
                bodyJSON: #"{"state":21}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await SystemPagesRESTAppIntent(
                serverId: id,
                method: "POST",
                path: "/api/backup/upload?agent_id=backup.local",
                bodyJSON: "{}"
            ).perform()
        }
        // The automations' intent sends no other page's command, performs no action but an
        // automation's, a script's or a scene's, and its REST intent sends nothing to another path
        // nor a configuration that is not an object.
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AutomationsAppIntent(serverId: id, command: .fireEvent, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AutomationsAppIntent(serverId: id, command: .traces, dataJSON: "[]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AutomationsAppIntent(
                serverId: id,
                command: .callService,
                dataJSON: #"{"domain":"homeassistant","service":"restart","service_data":{}}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AutomationsRESTAppIntent(serverId: id, method: "POST", path: "config/core/check_config")
                .perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AutomationsRESTAppIntent(
                serverId: id,
                method: "POST",
                path: "config/automation/config/1",
                bodyJSON: "[]"
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AutomationsRESTAppIntent(
                serverId: id,
                method: "GET",
                path: "config/automation/config/1",
                bodyJSON: "{}"
            ).perform()
        }
        // The voice assistants' intent sends no other page's command, writes no pipeline that is
        // not whole, and its REST intent sends nothing to another path, Cloud's least of all.
        await #expect(throws: ShortcutAppIntentError.self) {
            try await VoiceAppIntent(serverId: id, command: .fireEvent, dataJSON: "{}").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await VoiceAppIntent(serverId: id, command: .assistPipelines, dataJSON: "[]").perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await VoiceAppIntent(
                serverId: id,
                command: .createAssistPipeline,
                dataJSON: #"{"name":"Kitchen","language":"en"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await VoiceAppIntent(
                serverId: id,
                command: .deleteAssistPipeline,
                dataJSON: #"{"pipeline_id":"01hz","force":true}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await VoiceRESTAppIntent(
                serverId: id,
                method: "POST",
                path: "cloud/login",
                bodyJSON: #"{"email":"a@example.com","password":"s3cret"}"#
            ).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await VoiceRESTAppIntent(
                serverId: id,
                method: "POST",
                path: "tts_get_url",
                bodyJSON: #"{"platform":"tts.piper","message":"Hello","cache":false}"#
            ).perform()
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func anActionMustBeNamedAsDomainAndService() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let id = stub.server.identifier.rawValue
        await #expect(throws: ShortcutAppIntentError.self) {
            try await PerformDashboardActionAppIntent(serverId: id, action: "toggle", target: nil, data: nil).perform()
        }
        await #expect(throws: ShortcutAppIntentError.self) {
            try await PerformDashboardActionAppIntent(serverId: id, action: "light.toggle", target: "[]", data: nil)
                .perform()
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func anActionWithoutTargetOrDataSendsNothingBesideIt() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let id = stub.server.identifier.rawValue
        _ = try await PerformDashboardActionAppIntent(serverId: id, action: "scene.turn_on", target: "", data: nil)
            .perform()
        let sent = try #require(stub.sentData(named: "call_service"))
        #expect(sent["domain"] as? String == "scene")
        #expect((sent["service_data"] as? [String: Any])?.isEmpty == true)
    }
}
